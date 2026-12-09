import 'dart:math';

import 'package:two_eight_two/maestro/backend/achievement_progress.dart';
import 'package:two_eight_two/maestro/backend/fake_account.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/backend/fixture_ids.dart';
import 'package:two_eight_two/maestro/backend/fixture_spec.dart';
import 'package:two_eight_two/maestro/backend/fixture_text.dart';
import 'package:two_eight_two/models/models.dart';

/// Deterministically seeds a [FakeBackend] from a [FixtureSpec].
class FixtureBuilder {
  FixtureBuilder(this.backend, this.spec)
      : text = FixtureText(long: spec.longText),
        _random = Random(282);

  final FakeBackend backend;
  final FixtureSpec spec;
  final FixtureText text;
  final Random _random;
  final DateTime _now = DateTime.now();

  List<String> _otherUserIds = [];
  List<String> _followingIds = [];
  final List<String> _ownPostIds = [];

  void seed() {
    _seedCurrentUser();
    _seedOtherUsers();
    _seedFollows();
    _seedCurrentUserCompletions();
    _seedOtherUserCompletions();
    _seedOwnPosts();
    _seedOtherPosts();
    _seedNotifications();
    _seedSavedLists();
    _seedReviews();
    _seedMunroPictures();
    _seedAchievements();
    _seedOnboarding();
    backend.globalCompletionCount = spec.globalCompletionCount;
  }

  String? _picture(int index) => spec.includeImages ? backend.munros[index % backend.munros.length].pictureURL : null;

  void _seedCurrentUser() {
    backend.accounts[FixtureIds.currentUserEmail] = const FakeAccount(
      uid: FixtureIds.currentUserId,
      email: FixtureIds.currentUserEmail,
      password: FixtureIds.currentUserPassword,
    );
    final displayName = '${text.currentUserFirstName} ${text.currentUserLastName}';
    backend.users[FixtureIds.currentUserId] = AppUser(
      uid: FixtureIds.currentUserId,
      displayName: displayName,
      searchName: displayName.toLowerCase(),
      firstName: text.currentUserFirstName,
      lastName: text.currentUserLastName,
      bio: spec.completedMunroCount == 0 ? null : text.bio,
      profilePictureURL: _picture(5),
      signInMethod: 'email',
      platform: 'Android',
      appVersion: '2.1.0',
      dateCreated: _now.subtract(const Duration(days: 400)),
      profileVisibility: Privacy.public,
    );
  }

  void _seedOtherUsers() {
    _otherUserIds = List.generate(spec.otherUserCount, FixtureIds.otherUserId);
    for (var i = 0; i < spec.otherUserCount; i++) {
      final firstName = text.firstName(i);
      final lastName = text.lastName(i);
      final displayName = '$firstName $lastName';
      backend.users[_otherUserIds[i]] = AppUser(
        uid: _otherUserIds[i],
        displayName: displayName,
        searchName: displayName.toLowerCase(),
        firstName: firstName,
        lastName: lastName,
        bio: i % 4 == 0 ? text.bio : null,
        profilePictureURL: i % 3 == 0 ? _picture(i) : null,
        signInMethod: 'email',
        platform: i.isEven ? 'iOS' : 'Android',
        appVersion: '2.1.0',
        dateCreated: _now.subtract(Duration(days: 30 + i)),
        profileVisibility: i % 11 == 10 ? Privacy.hidden : Privacy.public,
      );
    }
  }

  void _seedFollows() {
    _followingIds = _otherUserIds.take(spec.followingCount).toList();
    for (final targetId in _followingIds) {
      backend.follows.add(FollowingRelationship(sourceId: FixtureIds.currentUserId, targetId: targetId));
    }
    final followerStart = spec.followingCount ~/ 2;
    for (final sourceId in _otherUserIds.skip(followerStart).take(spec.followerCount)) {
      backend.follows.add(FollowingRelationship(sourceId: sourceId, targetId: FixtureIds.currentUserId));
    }
  }

  void _seedCurrentUserCompletions() {
    final candidates = [...backend.munros]..shuffle(Random(7));
    if (spec.completedMunroCount < backend.munros.length) {
      candidates.removeWhere((m) => m.id == FixtureIds.benNevisId);
    }
    final dayOfYear = _now.difference(DateTime(_now.year)).inDays;
    for (var i = 0; i < spec.completedMunroCount && i < candidates.length; i++) {
      final completedAt = i < spec.completedThisYearCount
          ? _now.subtract(Duration(days: dayOfYear == 0 ? 0 : (i * 5) % dayOfYear, hours: 2))
          : DateTime(_now.year - 1 - (i % 3), (i % 12) + 1, (i % 27) + 1, 10);
      backend.completions.add(MunroCompletion(
        id: backend.newId('completion'),
        userId: FixtureIds.currentUserId,
        munroId: candidates[i].id,
        dateTimeCompleted: completedAt,
        dateTimeCreated: completedAt,
      ));
    }
  }

  void _seedOtherUserCompletions() {
    if (spec.maxOtherUserCompletions == 0) return;
    for (final userId in _otherUserIds) {
      final count = _random.nextInt(spec.maxOtherUserCompletions + 1);
      final start = _random.nextInt(backend.munros.length);
      for (var i = 0; i < count; i++) {
        final munro = backend.munros[(start + i) % backend.munros.length];
        backend.completions.add(MunroCompletion(
          id: backend.newId('completion'),
          userId: userId,
          munroId: munro.id,
          dateTimeCompleted: _now.subtract(Duration(days: 20 + i * 9)),
        ));
      }
    }
  }

  void _seedOwnPosts() {
    final ownCompletions = backend.completions.where((c) => c.userId == FixtureIds.currentUserId).toList();
    for (var p = 0; p < spec.ownPostCount; p++) {
      final postId = backend.newId('post');
      final createdAt = _now.subtract(Duration(days: p * 2, hours: 5));
      final linked = ownCompletions.skip(p * 2).take(2).toList();
      for (final completion in linked) {
        completion.postId = postId;
      }
      _ownPostIds.add(postId);
      backend.posts.add(Post(
        uid: postId,
        authorId: FixtureIds.currentUserId,
        title: _seasonTitle(createdAt),
        description: text.description(p),
        dateTimeCreated: createdAt,
        dateTimeCompleted: linked.isEmpty ? createdAt : linked.first.dateTimeCompleted,
        privacy: p % 5 == 4 ? Privacy.friends : Privacy.public,
        likes: spec.extraLikesPerPost,
        munroCountAtPostDateTime: spec.completedMunroCount - p,
      ));
      _seedPostPictures(postId: postId, authorId: FixtureIds.currentUserId, munroIds: linked.map((c) => c.munroId));
      _seedEngagement(postId: postId, postIndex: p);
    }
  }

  void _seedOtherPosts() {
    if (_otherUserIds.isEmpty) return;
    final nonFollowed = _otherUserIds.skip(spec.followingCount).toList();
    for (var p = 0; p < spec.othersPostCount; p++) {
      final fromFollowing = _followingIds.isNotEmpty && (nonFollowed.isEmpty || p % 10 < 7);
      final authorId = fromFollowing ? _followingIds[p % _followingIds.length] : nonFollowed[p % nonFollowed.length];
      final postId = backend.newId('post');
      final createdAt = _now.subtract(Duration(hours: p * 3 + 1, minutes: _random.nextInt(50)));
      final munroCount = 1 + _random.nextInt(p % 7 == 0 ? 6 : 3);
      final start = _random.nextInt(backend.munros.length);
      final munroIds = List.generate(munroCount, (i) => backend.munros[(start + i) % backend.munros.length].id);
      for (final munroId in munroIds) {
        backend.completions.add(MunroCompletion(
          id: backend.newId('completion'),
          userId: authorId,
          munroId: munroId,
          dateTimeCompleted: createdAt.subtract(const Duration(hours: 6)),
          postId: postId,
        ));
      }
      backend.posts.add(Post(
        uid: postId,
        authorId: authorId,
        title: _seasonTitle(createdAt),
        description: p % 4 == 3 ? null : text.description(p),
        dateTimeCreated: createdAt,
        dateTimeCompleted: createdAt.subtract(const Duration(hours: 6)),
        completionDuration: p.isEven ? Duration(hours: 4 + p % 6, minutes: 15) : null,
        privacy: p % 9 == 4 ? Privacy.friends : Privacy.public,
        likes: spec.extraLikesPerPost,
        munroCountAtPostDateTime: 10 + p,
      ));
      _seedPostPictures(postId: postId, authorId: authorId, munroIds: munroIds);
      _seedEngagement(postId: postId, postIndex: p);
    }
  }

  void _seedPostPictures({required String postId, required String authorId, required Iterable<int> munroIds}) {
    if (!spec.includeImages) return;
    for (final munroId in munroIds) {
      final count = _random.nextInt(3);
      for (var i = 0; i < count; i++) {
        backend.pictures.add(MunroPicture(
          uid: backend.newId('picture'),
          munroId: munroId,
          authorId: authorId,
          imageUrl: backend.munro(munroId)!.pictureURL,
          dateTime: _now,
          postId: postId,
          privacy: Privacy.public,
        ));
      }
    }
  }

  void _seedEngagement({required String postId, required int postIndex}) {
    if (_otherUserIds.isEmpty) return;
    final busy = postIndex < spec.busyPostCount;
    final likeCount = busy ? spec.maxLikesPerPost : _random.nextInt(min(spec.maxLikesPerPost, 12) + 1);
    final likerStart = _random.nextInt(_otherUserIds.length);
    for (var i = 0; i < likeCount && i < _otherUserIds.length; i++) {
      final userId = _otherUserIds[(likerStart + i) % _otherUserIds.length];
      backend.likes.add(Like(
        uid: backend.newId('like'),
        postId: postId,
        userId: userId,
        userDisplayName: backend.displayNameOf(userId),
        userProfilePictureURL: backend.profilePictureOf(userId),
        dateTimeCreated: _now.subtract(Duration(minutes: i * 7)),
      ));
    }
    if (postIndex % 3 == 1) {
      backend.likes.add(Like(
        uid: backend.newId('like'),
        postId: postId,
        userId: FixtureIds.currentUserId,
        userDisplayName: backend.displayNameOf(FixtureIds.currentUserId),
        userProfilePictureURL: backend.profilePictureOf(FixtureIds.currentUserId),
        dateTimeCreated: _now,
      ));
    }
    final commentCount = busy ? spec.maxCommentsPerPost : _random.nextInt(min(spec.maxCommentsPerPost, 6) + 1);
    for (var i = 0; i < commentCount; i++) {
      final authorId = i % 5 == 4 ? FixtureIds.currentUserId : _otherUserIds[(likerStart + i * 3) % _otherUserIds.length];
      backend.comments.add(Comment(
        uid: backend.newId('comment'),
        postId: postId,
        authorId: authorId,
        authorDisplayName: backend.displayNameOf(authorId),
        authorProfilePictureURL: backend.profilePictureOf(authorId),
        dateTime: _now.subtract(Duration(minutes: (commentCount - i) * 13)),
        commentText: text.comment(i),
      ));
    }
  }

  void _seedNotifications() {
    if (_otherUserIds.isEmpty) return;
    for (var n = 0; n < spec.notificationCount; n++) {
      final sourceId = _otherUserIds[(n * 7) % _otherUserIds.length];
      final type = _ownPostIds.isEmpty ? 'follow' : const ['like', 'comment', 'follow'][n % 3];
      backend.notifications.add(Notif(
        uid: backend.newId('notification'),
        postId: type == 'follow' ? null : _ownPostIds[n % _ownPostIds.length],
        targetId: FixtureIds.currentUserId,
        sourceId: sourceId,
        sourceDisplayName: backend.displayNameOf(sourceId),
        sourceProfilePictureURL: backend.profilePictureOf(sourceId),
        type: type,
        detail: switch (type) {
          'like' => 'liked your post.',
          'comment' => 'commented on your post.',
          _ => 'started following you.',
        },
        dateTime: _now.subtract(Duration(minutes: 5 + n * 47)),
        read: n >= spec.unreadNotificationCount,
      ));
    }
  }

  void _seedSavedLists() {
    for (var l = 0; l < spec.savedListCount; l++) {
      final munroIds = List.generate(
        spec.munrosPerSavedList,
        (i) => backend.munros[(l * 11 + i * 5) % backend.munros.length].id,
      ).toSet().toList();
      backend.savedLists.add(SavedList(
        uid: backend.newId('saved-list'),
        name: spec.savedListCount > 5 ? '${text.listName(l)} ${l + 1}' : text.listName(l),
        userId: FixtureIds.currentUserId,
        munroIds: munroIds,
        dateTimeCreated: _now.subtract(Duration(days: l)),
      ));
    }
  }

  void _seedReviews() {
    if (_otherUserIds.isEmpty || spec.maxReviewsPerMunro == 0) return;
    final busyIds = {FixtureIds.benNevisId, ...backend.munros.take(spec.busyMunroCount).map((m) => m.id)};
    for (final munro in backend.munros) {
      final count = busyIds.contains(munro.id) ? spec.maxReviewsPerMunro : _random.nextInt(4);
      for (var r = 0; r < count; r++) {
        final authorId = _otherUserIds[(munro.id + r * 13) % _otherUserIds.length];
        backend.reviews.add(Review(
          uid: backend.newId('review'),
          munroId: munro.id,
          authorId: authorId,
          authorDisplayName: backend.displayNameOf(authorId),
          authorProfilePictureURL: backend.profilePictureOf(authorId),
          dateTime: _now.subtract(Duration(days: r * 4 + 1)),
          rating: r % 7 == 6 ? 2 : 3 + (r + munro.id) % 3,
          text: text.review(r),
        ));
      }
    }
  }

  void _seedMunroPictures() {
    if (!spec.includeImages || _otherUserIds.isEmpty || spec.maxPicturesPerMunro == 0) return;
    for (final munro in backend.munros) {
      final busy = munro.id == FixtureIds.benNevisId || munro.id <= spec.busyMunroCount;
      final count = busy ? spec.maxPicturesPerMunro : _random.nextInt(3);
      for (var i = 0; i < count; i++) {
        backend.pictures.add(MunroPicture(
          uid: backend.newId('picture'),
          munroId: munro.id,
          authorId: _otherUserIds[(munro.id + i) % _otherUserIds.length],
          imageUrl: backend.munros[(munro.id + i) % backend.munros.length].pictureURL,
          dateTime: _now.subtract(Duration(days: i)),
          postId: 'photo-post-${munro.id}-$i',
          privacy: Privacy.public,
        ));
      }
    }
  }

  void _seedAchievements() {
    final areas = backend.munros.map((m) => m.area).toSet().toList()..sort();
    final achievements = <Achievement>[
      for (final count in const [1, 10, 25, 50, 100, 141, 200, 282])
        _achievement(
          type: AchievementTypes.totalCount,
          name: count == 1 ? 'First Summit' : '$count Munros',
          description: count == 1 ? 'Bag your first munro' : 'Bag $count munros',
          criteriaCount: count,
        ),
      _achievement(
        type: AchievementTypes.annualGoal,
        name: '${_now.year} Munro Challenge',
        description: 'Set and reach a munro target for ${_now.year}',
        criteriaValue: '${_now.year}',
        annualTarget: spec.annualGoalTarget,
      ),
      _achievement(
        type: AchievementTypes.annualGoal,
        name: '${_now.year - 1} Munro Challenge',
        description: 'Set and reach a munro target for ${_now.year - 1}',
        criteriaValue: '${_now.year - 1}',
        annualTarget: spec.annualGoalTarget == null ? null : 15,
      ),
      for (final area in areas.take(4))
        _achievement(
          type: AchievementTypes.areaGoal,
          name: '$area Complete',
          description: 'Bag every munro in $area',
          criteriaValue: area,
          criteriaCount: backend.munros.where((m) => m.area == area).length,
        ),
      _achievement(
        type: AchievementTypes.highestMunros,
        name: 'Top Ten',
        description: 'Bag the 10 highest munros',
        criteriaCount: 10,
      ),
      _achievement(
        type: AchievementTypes.lowestMunros,
        name: 'Low and Slow',
        description: 'Bag the 10 lowest munros',
        criteriaCount: 10,
      ),
      _achievement(
        type: AchievementTypes.multiMunroDay,
        name: 'Three in a Day',
        description: 'Bag 3 munros in a single day',
        criteriaCount: 3,
      ),
      _achievement(
        type: AchievementTypes.monthlyMunro,
        name: 'All Seasons',
        description: 'Bag a munro in every month of the year',
        criteriaCount: 12,
      ),
      _achievement(
        type: AchievementTypes.nameGoal,
        name: 'Ben There, Done That',
        description: 'Bag every munro whose name starts with Ben',
        criteriaValue: 'Ben',
        criteriaCount: backend.munros.where((m) => m.name.startsWith('Ben')).length,
      ),
    ];

    final progress = AchievementProgress(munros: backend.munros, completions: backend.completions);
    for (final achievement in achievements) {
      progress.apply(achievement);
      achievement.acknowledgedAt = achievement.completed ? _now.subtract(const Duration(days: 10)) : null;
    }
    if (spec.unacknowledgedAchievement) {
      final unlocked = achievements.lastWhere(
        (a) => a.type == AchievementTypes.totalCount && a.completed,
        orElse: () => achievements.first,
      );
      unlocked.acknowledgedAt = null;
    }
    backend.achievements.addAll(achievements);
  }

  Achievement _achievement({
    required String type,
    required String name,
    required String description,
    String? criteriaValue,
    int? criteriaCount,
    int? annualTarget,
  }) {
    return Achievement(
      userId: FixtureIds.currentUserId,
      achievementId: backend.newId('achievement'),
      dateTimeCreated: _now.subtract(const Duration(days: 365)),
      name: text.achievementName(name),
      description: description,
      type: type,
      criteriaValue: criteriaValue,
      criteriaCount: criteriaCount,
      annualTarget: annualTarget,
      progress: 0,
      completed: false,
    );
  }

  void _seedOnboarding() {
    backend.onboardingFeedPosts = List.generate(
      5,
      (i) => OnboardingFeedPost(
        id: 'onboarding-$i',
        displayName: '${text.firstName(i)} ${text.lastName(i)}',
        munroName: backend.munros[i * 17].name,
        profilePictureUrl: _picture(i * 17) ?? '',
        dateTimeCreated: _now.subtract(Duration(hours: i * 5 + 1)),
      ),
    );
    backend.onboardingTotals = OnboardingTotals(totalUsers: 12483, totalMunroCompletions: 98765);
    backend.onboardingAchievements = [
      OnboardingAchievements(name: text.achievementName('First Summit'), description: 'Bag your first munro'),
      OnboardingAchievements(name: text.achievementName('Three in a Day'), description: 'Bag 3 munros in one day'),
      OnboardingAchievements(name: text.achievementName('All Seasons'), description: 'A munro in every month'),
    ];
  }

  String _seasonTitle(DateTime date) {
    if (date.month == 12 || date.month <= 2) return 'Winter Hike';
    if (date.month <= 5) return 'Spring Hike';
    if (date.month <= 8) return 'Summer Hike';
    return 'Autumn Hike';
  }
}
