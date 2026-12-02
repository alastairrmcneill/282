class YearInReviewCommunity {
  final int year;
  final int postsCount;
  final int photosCount;
  final int reviewsCount;
  final int likesReceived;
  final int commentsReceived;
  final int newFollowers;
  final int communityClimbers;
  final int communitySummits;
  final int? communityTopMunroId;
  final int userSummits;
  final int percentile;

  const YearInReviewCommunity({
    required this.year,
    required this.postsCount,
    required this.photosCount,
    required this.reviewsCount,
    required this.likesReceived,
    required this.commentsReceived,
    required this.newFollowers,
    required this.communityClimbers,
    required this.communitySummits,
    required this.communityTopMunroId,
    required this.userSummits,
    required this.percentile,
  });

  bool get hasSocialActivity =>
      postsCount + photosCount + reviewsCount + likesReceived + commentsReceived + newFollowers > 0;

  static YearInReviewCommunity fromJSON(Map<String, dynamic> json) {
    int asInt(String key) => (json[key] as num?)?.toInt() ?? 0;

    return YearInReviewCommunity(
      year: asInt(YearInReviewCommunityFields.year),
      postsCount: asInt(YearInReviewCommunityFields.postsCount),
      photosCount: asInt(YearInReviewCommunityFields.photosCount),
      reviewsCount: asInt(YearInReviewCommunityFields.reviewsCount),
      likesReceived: asInt(YearInReviewCommunityFields.likesReceived),
      commentsReceived: asInt(YearInReviewCommunityFields.commentsReceived),
      newFollowers: asInt(YearInReviewCommunityFields.newFollowers),
      communityClimbers: asInt(YearInReviewCommunityFields.communityClimbers),
      communitySummits: asInt(YearInReviewCommunityFields.communitySummits),
      communityTopMunroId: (json[YearInReviewCommunityFields.communityTopMunroId] as num?)?.toInt(),
      userSummits: asInt(YearInReviewCommunityFields.userSummits),
      percentile: asInt(YearInReviewCommunityFields.percentile),
    );
  }
}

class YearInReviewCommunityFields {
  static const String year = 'year';
  static const String postsCount = 'posts_count';
  static const String photosCount = 'photos_count';
  static const String reviewsCount = 'reviews_count';
  static const String likesReceived = 'likes_received';
  static const String commentsReceived = 'comments_received';
  static const String newFollowers = 'new_followers';
  static const String communityClimbers = 'community_climbers';
  static const String communitySummits = 'community_summits';
  static const String communityTopMunroId = 'community_top_munro_id';
  static const String userSummits = 'user_summits';
  static const String percentile = 'percentile';
}
