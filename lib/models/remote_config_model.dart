class RemoteConfig {
  final int feedbackSurveyNumber;
  final String latestAppVersion;
  final int hardUpdateBuildNumber;
  final String whatsNew;
  final bool groupFilterNewIcon;
  final bool yearInReviewEnabled;
  final String yearInReviewStart;
  final String yearInReviewEnd;

  const RemoteConfig({
    required this.feedbackSurveyNumber,
    required this.latestAppVersion,
    required this.hardUpdateBuildNumber,
    required this.whatsNew,
    required this.groupFilterNewIcon,
    this.yearInReviewEnabled = true,
    this.yearInReviewStart = defaultYearInReviewStart,
    this.yearInReviewEnd = defaultYearInReviewEnd,
  });

  // "MM-DD". A window that wraps past 31 Dec reviews the year it started in.
  static const String defaultYearInReviewStart = '12-01';
  static const String defaultYearInReviewEnd = '01-31';

  static RemoteConfig get defaultConfig => RemoteConfig(
        feedbackSurveyNumber: 0,
        latestAppVersion: "1.0.0",
        hardUpdateBuildNumber: 0,
        whatsNew: "No new features this time. We are working hard to bring you new features soon.",
        groupFilterNewIcon: true,
      );

  @override
  String toString() {
    return '''RemoteConfig(
                feedbackSurveyNumber: $feedbackSurveyNumber, 
                latestAppVersion: $latestAppVersion, 
                hardUpdateBuildNumber: $hardUpdateBuildNumber, 
                whatsNew: $whatsNew, 
                groupFilterNewIcon: $groupFilterNewIcon, 
                yearInReviewEnabled: $yearInReviewEnabled, 
                yearInReviewStart: $yearInReviewStart, 
                yearInReviewEnd: $yearInReviewEnd, 
              )''';
  }
}

class RCFields {
  static const feedbackSurveyNumber = "feedback_survey_number";
  static const latestAppVersion = "latest_app_version";
  static const hardUpdateBuildNumber = "hard_update_build_number";
  static const whatsNew = "whats_new";
  static const groupFilterNewIcon = "group_filter_new_icon";
  static const yearInReviewEnabled = "year_in_review_enabled";
  static const yearInReviewStart = "year_in_review_start";
  static const yearInReviewEnd = "year_in_review_end";
}
