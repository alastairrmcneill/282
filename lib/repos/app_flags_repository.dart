import 'package:shared_preferences/shared_preferences.dart';

class AppFlagsRepository {
  AppFlagsRepository(this._prefs);
  final SharedPreferences _prefs;

  static const _kShowBulkMunroDialog = 'showBulkMunroDialog';
  static const _kMapTerrain = 'mapTerrain';
  static const _kLastFeedbackSurveyNumber = 'lastFeedbackSurveyNumber';
  static const _kFeedbackSurveyOpenCount = 'feedbackSurveyOpenCount';
  static const _kFeedbackSurveyOpenCountVersion = 'feedbackSurveyOpenCountVersion';
  static const _kLastAppUpdateDialogDate = 'lastAppUpdateDialogDate';
  static const _kFirstAppVersion = 'firstAppVersion';
  static const _kShowInAppOnboarding = 'showInAppOnboarding';
  static const _kOpenCount = 'open_count';
  static const _kOnboardingCompletedKey = 'onboarding_completed';
  static const _kMunroDetailOpenCount = 'munro_detail_open_count';
  static const _kLastReviewSentimentPromptDate = 'last_review_sentiment_prompt_date';
  static const _kShowStravaConnect = 'show_strava_connect';
  static const _kShownYearInReviewPrompt = 'shownYearInReviewPrompt';

  bool get onboardingCompleted => _prefs.getBool(_kOnboardingCompletedKey) ?? false;
  Future<void> setOnboardingCompleted(bool v) async {
    final ok = await _prefs.setBool(_kOnboardingCompletedKey, v);
    if (!ok) throw Exception('Failed to persist $_kOnboardingCompletedKey');
  }

  bool get mapTerrain => _prefs.getBool(_kMapTerrain) ?? true;
  Future<void> setMapTerrain(bool v) async {
    final ok = await _prefs.setBool(_kMapTerrain, v);
    if (!ok) throw Exception('Failed to persist $_kMapTerrain');
  }

  bool get showBulkMunroDialog => _prefs.getBool(_kShowBulkMunroDialog) ?? true;
  Future<void> setShowBulkMunroDialog(bool v) async {
    final ok = await _prefs.setBool(_kShowBulkMunroDialog, v);
    if (!ok) throw Exception('Failed to persist $_kShowBulkMunroDialog');
  }

  int get lastFeedbackSurveyNumber => _prefs.getInt(_kLastFeedbackSurveyNumber) ?? -1;
  Future<void> setLastFeedbackSurveyNumber(int v) async {
    final ok = await _prefs.setInt(_kLastFeedbackSurveyNumber, v);
    if (!ok) throw Exception('Failed to persist $_kLastFeedbackSurveyNumber');
  }

  int get feedbackSurveyOpenCount => _prefs.getInt(_kFeedbackSurveyOpenCount) ?? 0;
  Future<void> setFeedbackSurveyOpenCount(int v) async {
    final ok = await _prefs.setInt(_kFeedbackSurveyOpenCount, v);
    if (!ok) throw Exception('Failed to persist $_kFeedbackSurveyOpenCount');
  }

  int get feedbackSurveyOpenCountVersion => _prefs.getInt(_kFeedbackSurveyOpenCountVersion) ?? -1;
  Future<void> setFeedbackSurveyOpenCountVersion(int v) async {
    final ok = await _prefs.setInt(_kFeedbackSurveyOpenCountVersion, v);
    if (!ok) throw Exception('Failed to persist $_kFeedbackSurveyOpenCountVersion');
  }

  String get lastAppUpdateDialogDate => _prefs.getString(_kLastAppUpdateDialogDate) ?? '2000-01-01';
  Future<void> setLastAppUpdateDialogDate(String isoDate) async {
    final ok = await _prefs.setString(_kLastAppUpdateDialogDate, isoDate);
    if (!ok) throw Exception('Failed to persist $_kLastAppUpdateDialogDate');
  }

  bool showWhatsNewDialog(String version) => _prefs.getBool('showWhatsNewDialog-$version') ?? true;

  Future<void> setShownWhatsNewDialog(String version) async {
    final ok = await _prefs.setBool('showWhatsNewDialog-$version', false);
    if (!ok) throw Exception('Failed to persist showWhatsNewDialog-$version');
  }

  String? get firstAppVersion => _prefs.getString(_kFirstAppVersion);
  Future<void> setFirstAppVersion(String v) async {
    final ok = await _prefs.setString(_kFirstAppVersion, v);
    if (!ok) throw Exception('Failed to persist $_kFirstAppVersion');
  }

  bool showInAppOnboarding(String userId) => _prefs.getBool("$_kShowInAppOnboarding-$userId") ?? true;
  Future<void> setShowInAppOnboarding(String userId, bool v) async {
    final ok = await _prefs.setBool("$_kShowInAppOnboarding-$userId", v);
    if (!ok) throw Exception('Failed to persist $_kShowInAppOnboarding');
  }

  bool get showStravaConnect => _prefs.getBool(_kShowStravaConnect) ?? true;
  Future<void> setShowStravaConnect(bool v) async {
    final ok = await _prefs.setBool(_kShowStravaConnect, v);
    if (!ok) throw Exception('Failed to persist $_kShowStravaConnect');
  }

  bool hasShownYearInReviewPrompt(int year) => _prefs.getBool('$_kShownYearInReviewPrompt-$year') ?? false;
  Future<void> setShownYearInReviewPrompt(int year) async {
    final ok = await _prefs.setBool('$_kShownYearInReviewPrompt-$year', true);
    if (!ok) throw Exception('Failed to persist $_kShownYearInReviewPrompt-$year');
  }

  bool hasShownAnnualChallengeDialog(String key) => _prefs.getBool('shownAnnualChallengeDialog-$key') ?? false;
  Future<void> setShownAnnualChallengeDialog(String key) async {
    final ok = await _prefs.setBool('shownAnnualChallengeDialog-$key', true);
    if (!ok) throw Exception('Failed to persist shownAnnualChallengeDialog-$key');
  }

  int get openCount => _prefs.getInt(_kOpenCount) ?? 0;
  Future<void> setOpenCount(int v) async {
    final ok = await _prefs.setInt(_kOpenCount, v);
    if (!ok) throw Exception('Failed to persist $_kOpenCount');
  }

  Future<void> incrementOpenCount() => setOpenCount(openCount + 1);

  int get munroDetailOpenCount => _prefs.getInt(_kMunroDetailOpenCount) ?? 0;
  Future<void> setMunroDetailOpenCount(int v) async {
    final ok = await _prefs.setInt(_kMunroDetailOpenCount, v);
    if (!ok) throw Exception('Failed to persist $_kMunroDetailOpenCount');
  }

  Future<void> incrementMunroDetailOpenCount() => setMunroDetailOpenCount(munroDetailOpenCount + 1);

  DateTime? get lastReviewSentimentPromptDate {
    final raw = _prefs.getString(_kLastReviewSentimentPromptDate);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setLastReviewSentimentPromptDate(DateTime v) async {
    final ok = await _prefs.setString(_kLastReviewSentimentPromptDate, v.toIso8601String());
    if (!ok) throw Exception('Failed to persist $_kLastReviewSentimentPromptDate');
  }
}
