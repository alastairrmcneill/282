import 'package:two_eight_two/maestro/backend/fake_account.dart';
import 'package:two_eight_two/maestro/backend/fake_backend_config.dart';
import 'package:two_eight_two/maestro/backend/fake_backend_exception.dart';
import 'package:two_eight_two/models/models.dart';

/// In-memory stand-in for Supabase/Firebase used by the Maestro harness.
/// Fake repositories read and write these collections, and the `*View`
/// helpers fill in the denormalised fields the real database views return.
class FakeBackend {
  FakeBackend({required this.config, required this.munros});

  final FakeBackendConfig config;
  final List<Munro> munros;

  String? currentUserId;
  int? declaredAge;
  int globalCompletionCount = 0;
  Map<String, Object> remoteConfig = {};

  final Map<String, FakeAccount> accounts = {};
  final Map<String, AppUser> users = {};
  final List<FollowingRelationship> follows = [];
  final List<Post> posts = [];
  final List<Comment> comments = [];
  final List<Like> likes = [];
  final List<Notif> notifications = [];
  final List<SavedList> savedLists = [];
  final List<MunroCompletion> completions = [];
  final List<Review> reviews = [];
  final List<MunroPicture> pictures = [];
  final List<Achievement> achievements = [];
  final List<BlockedUserRelationship> blockedUsers = [];
  final List<Report> reports = [];
  final List<AppFeedback> feedback = [];
  List<OnboardingFeedPost> onboardingFeedPosts = [];
  OnboardingTotals onboardingTotals = OnboardingTotals(totalUsers: 0, totalMunroCompletions: 0);
  List<OnboardingAchievements> onboardingAchievements = [];

  int _nextId = 0;

  String newId(String prefix) => '$prefix-${++_nextId}';

  Future<T> run<T>(String operation, T Function() body) async {
    await Future<void>.delayed(config.latency);
    if (config.shouldFail(operation)) throw FakeBackendException(operation);
    return body();
  }

  Munro? munro(int id) {
    for (final munro in munros) {
      if (munro.id == id) return munro;
    }
    return null;
  }

  String displayNameOf(String uid) => users[uid]?.displayName ?? '';

  String? profilePictureOf(String uid) => users[uid]?.profilePictureURL;

  Set<int> completedMunroIds(String uid) =>
      completions.where((c) => c.userId == uid).map((c) => c.munroId).toSet();

  bool isFollowing({required String sourceId, required String targetId}) =>
      follows.any((f) => f.sourceId == sourceId && f.targetId == targetId);

  bool canView({required Post post, required String? viewerId}) {
    if (post.authorId == viewerId) return true;
    if (post.privacy == Privacy.public) return true;
    if (post.privacy == Privacy.friends && viewerId != null) {
      return isFollowing(sourceId: viewerId, targetId: post.authorId);
    }
    return false;
  }

  Post postView(Post post) {
    final postCompletions = completions.where((c) => c.postId == post.uid).toList();
    final includedMunroIds = postCompletions.map((c) => c.munroId).toSet().toList();
    // Like the posts view: the earliest of the post's completions, or now when it has none.
    final completedAt = postCompletions.isEmpty
        ? null
        : postCompletions.map((c) => c.dateTimeCompleted).reduce((a, b) => a.isBefore(b) ? a : b);
    final imageUrlsMap = <int, List<String>>{};
    for (final picture in pictures.where((p) => p.postId == post.uid)) {
      imageUrlsMap.putIfAbsent(picture.munroId, () => []).add(picture.imageUrl);
    }
    return post.copyWith(
      authorDisplayName: displayNameOf(post.authorId),
      authorProfilePictureURL: profilePictureOf(post.authorId),
      includedMunroIds: includedMunroIds,
      dateTimeCompleted: completedAt ?? post.dateTimeCompleted ?? DateTime.now(),
      imageUrlsMap: imageUrlsMap,
      likes: likes.where((l) => l.postId == post.uid).length,
      comments: comments.where((c) => c.postId == post.uid).length,
      munroCountAtPostDateTime: post.munroCountAtPostDateTime ??
          completions
              .where((c) => c.userId == post.authorId && !c.dateTimeCompleted.isAfter(post.dateTimeCreated))
              .map((c) => c.munroId)
              .toSet()
              .length,
    );
  }

  FollowingRelationship followView(FollowingRelationship relationship) {
    final target = users[relationship.targetId];
    final source = users[relationship.sourceId];
    return FollowingRelationship(
      sourceId: relationship.sourceId,
      targetId: relationship.targetId,
      targetDisplayName: target?.displayName,
      targetProfilePictureURL: target?.profilePictureURL,
      targetSearchName: target?.searchName,
      sourceDisplayName: source?.displayName,
      sourceProfilePictureURL: source?.profilePictureURL,
      sourceMunrosCompleted: completedMunroIds(relationship.sourceId).length,
      targetMunrosCompleted: completedMunroIds(relationship.targetId).length,
    );
  }

  Comment commentView(Comment comment) => comment.copyWith(
        authorDisplayName: displayNameOf(comment.authorId),
        authorProfilePictureURL: profilePictureOf(comment.authorId),
      );

  Review reviewView(Review review) => review.copyWith(
        authorDisplayName: displayNameOf(review.authorId),
        authorProfilePictureURL: profilePictureOf(review.authorId),
      );

  Like likeView(Like like) => like.copyWith(
        userDisplayName: displayNameOf(like.userId),
        userProfilePictureURL: profilePictureOf(like.userId),
      );

  /// Newest first, then keyset-paginated after [lastPost] like the real RPCs.
  List<Post> pageOfPosts(Iterable<Post> source, {Post? lastPost, int limit = 10}) {
    final sorted = source.toList()
      ..sort((a, b) {
        final byDate = b.dateTimeCreated.compareTo(a.dateTimeCreated);
        return byDate != 0 ? byDate : b.uid.compareTo(a.uid);
      });
    var start = 0;
    if (lastPost != null) {
      final index = sorted.indexWhere((p) => p.uid == lastPost.uid);
      start = index == -1 ? sorted.length : index + 1;
    }
    return sorted.skip(start).take(limit).map(postView).toList();
  }

  List<T> page<T>(List<T> source, {required int offset, required int pageSize}) =>
      source.skip(offset).take(pageSize).toList();
}
