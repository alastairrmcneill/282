class RemoteConfig {
  final int feedbackSurveyNumber;
  final String latestAppVersion;
  final int hardUpdateBuildNumber;
  final String whatsNew;
  final bool groupFilterNewIcon;
  final int yearInReviewYear;
  final bool stravaConnectEnabled;

  const RemoteConfig({
    required this.feedbackSurveyNumber,
    required this.latestAppVersion,
    required this.hardUpdateBuildNumber,
    required this.whatsNew,
    required this.groupFilterNewIcon,
    required this.yearInReviewYear,
    required this.stravaConnectEnabled,
  });

  static RemoteConfig get defaultConfig => RemoteConfig(
    feedbackSurveyNumber: 0,
    latestAppVersion: "1.0.0",
    hardUpdateBuildNumber: 0,
    whatsNew: "No new features this time. We are working hard to bring you new features soon.",
    groupFilterNewIcon: true,
    yearInReviewYear: 2026,
    stravaConnectEnabled: false,
  );

  @override
  String toString() {
    return '''RemoteConfig(
                feedbackSurveyNumber: $feedbackSurveyNumber, 
                latestAppVersion: $latestAppVersion, 
                hardUpdateBuildNumber: $hardUpdateBuildNumber, 
                whatsNew: $whatsNew, 
                groupFilterNewIcon: $groupFilterNewIcon, 
                yearInReviewYear: $yearInReviewYear,
                stravaConnectEnabled: $stravaConnectEnabled,
              )''';
  }
}

class RCFields {
  static const feedbackSurveyNumber = "feedback_survey_number";
  static const latestAppVersion = "latest_app_version";
  static const hardUpdateBuildNumber = "hard_update_build_number";
  static const whatsNew = "whats_new";
  static const groupFilterNewIcon = "group_filter_new_icon";
  static const yearInReviewYear = "year_in_review_year";
  static const stravaConnectEnabled = "strava_connect_enabled";
}
