import 'package:intl/intl.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class StartupOverlayPolicies {
  final RemoteConfigState _remoteConfig;
  final OverlayIntentState _overlayIntentState;
  final AppFlagsRepository _appFlagsRepository;
  final AppInfoRepository _appInfoRepository;
  final MunroMatchesRepository _munroMatchesRepository;
  final StravaConnectionsRepository _stravaConnectionsRepository;
  final AuthState _authState;

  const StartupOverlayPolicies(
    this._remoteConfig,
    this._overlayIntentState,
    this._appFlagsRepository,
    this._appInfoRepository,
    this._munroMatchesRepository,
    this._stravaConnectionsRepository,
    this._authState,
  );

  void maybeEnqueueHardUpdate() {
    int currentBuildNumber = _appInfoRepository.buildNumber;
    int latestBuildNumber = _remoteConfig.config.hardUpdateBuildNumber;

    if (currentBuildNumber < latestBuildNumber) {
      _overlayIntentState.enqueue(HardUpdateDialogIntent());
    }
  }

  void maybeEnqueueSoftUpdate() {
    String appVersion = _appInfoRepository.version;
    String latestAppVersion = _remoteConfig.config.latestAppVersion;

    bool newVersionAvailable = _isVersionOlder(appVersion, latestAppVersion);

    if (!newVersionAvailable) return;

    String lastAppUpdateDialogDateString = _appFlagsRepository.lastAppUpdateDialogDate;

    DateTime lastAppUpdateDialogDate = DateFormat("dd/MM/yyyy").parse(lastAppUpdateDialogDateString);
    DateTime today = DateTime.now();

    if (today.difference(lastAppUpdateDialogDate).inDays < 1) return;

    String whatsNew = _remoteConfig.config.whatsNew;

    _overlayIntentState.enqueue(
      SoftUpdateDialogIntent(
        currentVersion: appVersion,
        latestVersion: latestAppVersion,
        whatsNew: whatsNew,
      ),
    );
  }

  void maybeEnqueueWhatsNew() {
    String version = "2.1.0"; // TODO update this to the version you want to show a whats new for;
    bool showWhatsNewDialog = _appFlagsRepository.showWhatsNewDialog(version);

    String? firstAppVersion = _appFlagsRepository.firstAppVersion;

    if (firstAppVersion == null) {
      _appFlagsRepository.setFirstAppVersion(version);
      return;
    }

    if (firstAppVersion == version) return;

    if (showWhatsNewDialog) {
      _overlayIntentState.enqueue(WhatsNewDialogIntent(version: version));
    }
  }

  void maybeEnqueueYearInReview({String? userId, List<MunroCompletion>? munroCompletions, DateTime? now}) {
    // Check date
    int year = _remoteConfig.config.yearInReviewYear;

    now ??= DateTime.now();
    DateTime startDate = DateTime(year, 12, 1);
    DateTime endDate = DateTime(year + 1, 1, 31);

    if (_appFlagsRepository.hasShownYearInReviewPrompt(year)) return;
    if (now.isBefore(startDate) || now.isAfter(endDate)) return;

    // Checked logged in user
    if (userId == null) return;

    // Check number of munros done this year
    if (munroCompletions == null) return;
    if (munroCompletions.where((e) => e.dateTimeCompleted.year == year).length < 2) return;

    _overlayIntentState.enqueue(YearInReviewOverlayIntent(year: year));
  }

  static const int _kFeedbackSurveyMinOpens = 3;

  void maybeEnqueueAppSurvey() {
    int currentFeedbackSurveyNumber = _remoteConfig.config.feedbackSurveyNumber;

    int lastFeedbackSurveyNumber = _appFlagsRepository.lastFeedbackSurveyNumber;

    if (lastFeedbackSurveyNumber == -1) {
      // First ever open: baseline one behind current so this survey is immediately
      // pending, rather than being silently skipped forever.
      lastFeedbackSurveyNumber = currentFeedbackSurveyNumber - 1;
      _appFlagsRepository.setLastFeedbackSurveyNumber(lastFeedbackSurveyNumber);
    }

    if (currentFeedbackSurveyNumber <= lastFeedbackSurveyNumber) return;

    int openCount = _appFlagsRepository.feedbackSurveyOpenCountVersion == currentFeedbackSurveyNumber
        ? _appFlagsRepository.feedbackSurveyOpenCount
        : 0;

    openCount += 1;
    _appFlagsRepository.setFeedbackSurveyOpenCountVersion(currentFeedbackSurveyNumber);
    _appFlagsRepository.setFeedbackSurveyOpenCount(openCount);

    if (openCount >= _kFeedbackSurveyMinOpens) {
      _overlayIntentState.enqueue(FeedbackSurveyIntent(surveyNumber: currentFeedbackSurveyNumber));
    }
  }

  bool _isVersionOlder(String version1, String version2) {
    // returns true if version1 is older than version2

    List<int> v1 = version1.split('.').map(int.parse).toList();
    List<int> v2 = version2.split('.').map(int.parse).toList();

    // Compare each component
    for (int i = 0; i < v1.length; i++) {
      if (v1[i] < v2[i]) return true; // version1 is older
      if (v1[i] > v2[i]) return false; // version1 is newer
    }
    return false;
  }

  Future<void> maybeEnqueueStravaConnect() async {
    final stravaConnectEnabled = _remoteConfig.config.stravaConnectEnabled;
    if (!stravaConnectEnabled) return;
    final userId = _authState.currentUserId;
    if (userId == null) return;

    if (!_appFlagsRepository.showStravaConnect) return;

    try {
      final connection = await _stravaConnectionsRepository.stravaConnectionForUser(userId: userId);
      if (connection != null && connection.revokedAt == null) {
        // Never offer it again, even if they disconnect later.
        await _appFlagsRepository.setShowStravaConnect(false);
        return;
      }
    } catch (_) {
      // Can't tell if they're connected, so ask on a later launch.
      return;
    }

    _overlayIntentState.enqueue(StravaConnectIntent());
  }

  Future<void> maybeEnqueueStravaActivity() async {
    if (!_remoteConfig.config.stravaConnectEnabled) return;
    final userId = _authState.currentUserId;
    if (userId == null) return;

    final pendingMatches = await _munroMatchesRepository.getUsersPendingActivityReviews(userId: userId);

    if (pendingMatches.isNotEmpty) {
      _overlayIntentState.enqueue(StravaReviewActivityIntent(latestActivityId: pendingMatches.first.activity.id));
    }
  }
}
