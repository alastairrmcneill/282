import 'package:two_eight_two/maestro/backend/fake_backend_config.dart';
import 'package:two_eight_two/maestro/backend/fixture_ids.dart';
import 'package:two_eight_two/maestro/backend/fixture_spec.dart';
import 'package:two_eight_two/maestro/harness/maestro_scenario.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

/// Everything needed to put the app into a [MaestroScenario]: the data the
/// fake backend is seeded with, how it misbehaves, and the device state
/// (preferences, declared age, font scale) the app starts with.
class ScenarioSetup {
  const ScenarioSetup({
    required this.spec,
    this.backendConfig = const FakeBackendConfig(),
    this.signedIn = true,
    this.declaredAge = 30,
    this.textScale = 1.0,
    this.remoteConfig = const {},
    this.preferences = const {},
  });

  final FixtureSpec spec;
  final FakeBackendConfig backendConfig;
  final bool signedIn;
  final int? declaredAge;
  final double textScale;
  final Map<String, Object> remoteConfig;
  final Map<String, Object> preferences;

  /// Logged errors are expected when the backend is told to fail, so they're
  /// only treated as test failures in scenarios where every call succeeds.
  bool get reportLoggedErrors => !backendConfig.failAll;

  static const FakeBackendConfig _failAfterSignIn = FakeBackendConfig(
    failAll: true,
    alwaysSucceed: {'auth.', 'users.readUserFromUid', 'munros.'},
  );

  static Map<String, Object> get _returningUser => {
        'onboarding_completed': true,
        LocalStorageFields.ageGateAllowed: true,
        'showInAppOnboarding-${FixtureIds.currentUserId}': false,
        'showBulkMunroDialog': false,
      };

  factory ScenarioSetup.of(MaestroScenario scenario) {
    switch (scenario) {
      case MaestroScenario.firstRun:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          signedIn: false,
          declaredAge: null,
        );
      case MaestroScenario.firstRunOffline:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          backendConfig: const FakeBackendConfig(failAll: true),
          signedIn: false,
          declaredAge: null,
        );
      case MaestroScenario.happy:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          preferences: {
            'onboarding_completed': true,
            'showInAppOnboarding-${FixtureIds.currentUserId}': false,
          },
        );
      case MaestroScenario.empty:
        return ScenarioSetup(spec: FixtureSpec.empty(), preferences: _returningUser);
      case MaestroScenario.errors:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          backendConfig: _failAfterSignIn,
          preferences: _returningUser,
        );
      case MaestroScenario.lotsOfData:
        return ScenarioSetup(spec: FixtureSpec.huge(), preferences: _returningUser);
      case MaestroScenario.longText:
        return ScenarioSetup(
          spec: FixtureSpec.typical(longText: true),
          remoteConfig: {RCFields.groupFilterNewIcon: true},
          preferences: _returningUser,
        );
      case MaestroScenario.largeText:
        return ScenarioSetup(
          spec: FixtureSpec.typical(longText: true),
          textScale: 1.3,
          preferences: {
            ..._returningUser,
            SettingsFields.themeMode: ThemeModeOption.dark,
          },
        );
      case MaestroScenario.under13:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          declaredAge: 10,
          preferences: {'onboarding_completed': true},
          signedIn: false,
        );
      case MaestroScenario.announcements:
        return ScenarioSetup(
          spec: FixtureSpec.typical(longText: true, unacknowledgedAchievement: true),
          remoteConfig: {
            RCFields.latestAppVersion: '99.0.0',
            RCFields.whatsNew: _longWhatsNew,
            RCFields.feedbackSurveyNumber: 7,
          },
          preferences: {
            ..._returningUser,
            'firstAppVersion': '1.0.0',
            'lastFeedbackSurveyNumber': 6,
            'feedbackSurveyOpenCountVersion': 7,
            'feedbackSurveyOpenCount': 2,
          },
        );
      case MaestroScenario.hardUpdate:
        return ScenarioSetup(
          spec: FixtureSpec.typical(),
          remoteConfig: {RCFields.hardUpdateBuildNumber: 999999999},
          preferences: _returningUser,
        );
    }
  }

  static const _longWhatsNew = 'Brand new group filter so you can see which Munros you and your friends have left to '
      'climb together;Weather forecasts now show sunrise and sunset for every day of the week ahead;'
      'Completely redesigned profile with your achievements, saved lists and a much longer description than '
      'anyone would ever expect to fit on a single line;Bug fixes and performance improvements';
}
