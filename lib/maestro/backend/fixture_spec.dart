/// How much data, and what kind of text, a scenario is seeded with.
class FixtureSpec {
  final bool longText;
  final bool includeImages;
  final int otherUserCount;
  final int followingCount;
  final int followerCount;
  final int maxOtherUserCompletions;
  final int othersPostCount;
  final int ownPostCount;
  final int busyPostCount;
  final int maxCommentsPerPost;
  final int maxLikesPerPost;
  final int extraLikesPerPost;
  final int notificationCount;
  final int unreadNotificationCount;
  final int savedListCount;
  final int munrosPerSavedList;
  final int completedMunroCount;
  final int completedThisYearCount;
  final int busyMunroCount;
  final int maxReviewsPerMunro;
  final int maxPicturesPerMunro;
  final int globalCompletionCount;
  final int? annualGoalTarget;
  final bool unacknowledgedAchievement;

  const FixtureSpec({
    this.longText = false,
    this.includeImages = true,
    required this.otherUserCount,
    required this.followingCount,
    required this.followerCount,
    required this.maxOtherUserCompletions,
    required this.othersPostCount,
    required this.ownPostCount,
    required this.busyPostCount,
    required this.maxCommentsPerPost,
    required this.maxLikesPerPost,
    required this.extraLikesPerPost,
    required this.notificationCount,
    required this.unreadNotificationCount,
    required this.savedListCount,
    required this.munrosPerSavedList,
    required this.completedMunroCount,
    required this.completedThisYearCount,
    required this.busyMunroCount,
    required this.maxReviewsPerMunro,
    required this.maxPicturesPerMunro,
    required this.globalCompletionCount,
    required this.annualGoalTarget,
    required this.unacknowledgedAchievement,
  });

  factory FixtureSpec.typical({
    bool longText = false,
    bool includeImages = true,
    bool? unacknowledgedAchievement,
  }) =>
      FixtureSpec(
        longText: longText,
        includeImages: includeImages,
        otherUserCount: 30,
        followingCount: 12,
        followerCount: 15,
        maxOtherUserCompletions: 40,
        othersPostCount: 30,
        ownPostCount: 6,
        busyPostCount: 2,
        maxCommentsPerPost: 6,
        maxLikesPerPost: 12,
        extraLikesPerPost: 0,
        notificationCount: 20,
        unreadNotificationCount: 5,
        savedListCount: 3,
        munrosPerSavedList: 4,
        completedMunroCount: 37,
        completedThisYearCount: 8,
        busyMunroCount: 10,
        maxReviewsPerMunro: 8,
        maxPicturesPerMunro: 6,
        globalCompletionCount: 48213,
        annualGoalTarget: 20,
        unacknowledgedAchievement: unacknowledgedAchievement ?? !longText,
      );

  factory FixtureSpec.empty({bool includeImages = true}) => FixtureSpec(
        includeImages: includeImages,
        otherUserCount: 30,
        followingCount: 0,
        followerCount: 0,
        maxOtherUserCompletions: 0,
        othersPostCount: 0,
        ownPostCount: 0,
        busyPostCount: 0,
        maxCommentsPerPost: 0,
        maxLikesPerPost: 0,
        extraLikesPerPost: 0,
        notificationCount: 0,
        unreadNotificationCount: 0,
        savedListCount: 0,
        munrosPerSavedList: 0,
        completedMunroCount: 0,
        completedThisYearCount: 0,
        busyMunroCount: 0,
        maxReviewsPerMunro: 0,
        maxPicturesPerMunro: 0,
        globalCompletionCount: 0,
        annualGoalTarget: null,
        unacknowledgedAchievement: false,
      );

  factory FixtureSpec.huge({bool includeImages = true}) => FixtureSpec(
        includeImages: includeImages,
        otherUserCount: 1500,
        followingCount: 900,
        followerCount: 1400,
        maxOtherUserCompletions: 30,
        othersPostCount: 400,
        ownPostCount: 60,
        busyPostCount: 5,
        maxCommentsPerPost: 150,
        maxLikesPerPost: 300,
        extraLikesPerPost: 12000,
        notificationCount: 450,
        unreadNotificationCount: 120,
        savedListCount: 25,
        munrosPerSavedList: 40,
        completedMunroCount: 282,
        completedThisYearCount: 60,
        busyMunroCount: 20,
        maxReviewsPerMunro: 60,
        maxPicturesPerMunro: 60,
        globalCompletionCount: 9876543,
        annualGoalTarget: 100,
        unacknowledgedAchievement: false,
      );
}
