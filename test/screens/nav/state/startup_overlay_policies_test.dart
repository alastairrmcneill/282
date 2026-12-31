import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/nav/state/overlay_intent_state.dart';
import 'package:two_eight_two/screens/nav/state/remote_config_state.dart';
import 'package:two_eight_two/screens/nav/state/startup_overlay_policies.dart';
import 'package:two_eight_two/screens/notifiers.dart';

import 'startup_overlay_policies_test.mocks.dart';

@GenerateMocks([
  RemoteConfigState,
  OverlayIntentState,
  AppFlagsRepository,
  AppInfoRepository,
  MunroMatchesRepository,
  AuthState,
])
class _StravaConnections extends Fake implements StravaConnectionsRepository {
  StravaConnection? connection;
  bool fails = false;

  @override
  Future<StravaConnection?> stravaConnectionForUser({required String userId}) async =>
      fails ? throw Exception('offline') : connection;
}

void main() {
  late MockRemoteConfigState mockRemoteConfigState;
  late MockOverlayIntentState mockOverlayIntentState;
  late MockAppFlagsRepository mockAppFlagsRepository;
  late MockAppInfoRepository mockAppInfoRepository;
  late MockMunroMatchesRepository mockMunroMatchesRepository;
  late MockAuthState mockAuthState;
  late StartupOverlayPolicies policies;
  late _StravaConnections stravaConnections;

  setUp(() {
    mockRemoteConfigState = MockRemoteConfigState();
    mockOverlayIntentState = MockOverlayIntentState();
    mockAppFlagsRepository = MockAppFlagsRepository();
    mockAppInfoRepository = MockAppInfoRepository();
    mockMunroMatchesRepository = MockMunroMatchesRepository();
    mockAuthState = MockAuthState();

    policies = StartupOverlayPolicies(
      mockRemoteConfigState,
      mockOverlayIntentState,
      mockAppFlagsRepository,
      mockAppInfoRepository,
      mockMunroMatchesRepository,
      stravaConnections = _StravaConnections(),
      mockAuthState,
    );

    // Default remote config to something sensible for tests.
    when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
      feedbackSurveyNumber: 1,
      latestAppVersion: '1.0.0',
      hardUpdateBuildNumber: 0,
      whatsNew: 'New features',
      groupFilterNewIcon: true,
      yearInReviewYear: 2026,
      stravaConnectEnabled: true,
    ));

    // `maybeEnqueueWhatsNew()` calls this before checking `firstAppVersion`.
    when(mockAppFlagsRepository.showWhatsNewDialog(any)).thenReturn(true);
  });

  group('StartupOverlayPolicies', () {
    group('maybeEnqueueHardUpdate', () {
      test('should enqueue HardUpdateDialogIntent when current build is lower', () {
        // Arrange
        when(mockAppInfoRepository.buildNumber).thenReturn(100);
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 101,
          whatsNew: 'New features',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        // Act
        policies.maybeEnqueueHardUpdate();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(isA<HardUpdateDialogIntent>()),
          ),
        ).called(1);
      });

      test('should not enqueue when current build is equal', () {
        // Arrange
        when(mockAppInfoRepository.buildNumber).thenReturn(101);
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 101,
          whatsNew: 'New features',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        // Act
        policies.maybeEnqueueHardUpdate();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when current build is higher', () {
        // Arrange
        when(mockAppInfoRepository.buildNumber).thenReturn(200);
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 101,
          whatsNew: 'New features',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        // Act
        policies.maybeEnqueueHardUpdate();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });
    });

    group('maybeEnqueueSoftUpdate', () {
      test('should not enqueue when no newer version is available', () {
        // Arrange
        when(mockAppInfoRepository.version).thenReturn('1.2.3');
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.2.3',
          hardUpdateBuildNumber: 0,
          whatsNew: 'Release notes',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        // Act
        policies.maybeEnqueueSoftUpdate();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when version is older but dialog was shown today', () {
        // Arrange
        when(mockAppInfoRepository.version).thenReturn('1.0.0');
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.1.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'Release notes',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
        when(mockAppFlagsRepository.lastAppUpdateDialogDate).thenReturn(today);

        // Act
        policies.maybeEnqueueSoftUpdate();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should enqueue SoftUpdateDialogIntent when version is older and last shown is old enough', () {
        // Arrange
        when(mockAppInfoRepository.version).thenReturn('1.0.0');
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.1.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'Release notes',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        final oldEnough = DateFormat('dd/MM/yyyy').format(
          DateTime.now().subtract(const Duration(days: 2)),
        );
        when(mockAppFlagsRepository.lastAppUpdateDialogDate).thenReturn(oldEnough);

        // Act
        policies.maybeEnqueueSoftUpdate();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(
              isA<SoftUpdateDialogIntent>()
                  .having((i) => i.currentVersion, 'currentVersion', '1.0.0')
                  .having((i) => i.latestVersion, 'latestVersion', '1.1.0')
                  .having((i) => i.whatsNew, 'whatsNew', 'Release notes'),
            ),
          ),
        ).called(1);
      });

      test('should treat 1.2.0 as older than 1.10.0 and enqueue when allowed by date', () {
        // Arrange
        when(mockAppInfoRepository.version).thenReturn('1.2.0');
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.10.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'Big update',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));

        final oldEnough = DateFormat('dd/MM/yyyy').format(
          DateTime.now().subtract(const Duration(days: 2)),
        );
        when(mockAppFlagsRepository.lastAppUpdateDialogDate).thenReturn(oldEnough);

        // Act
        policies.maybeEnqueueSoftUpdate();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(
              isA<SoftUpdateDialogIntent>()
                  .having((i) => i.currentVersion, 'currentVersion', '1.2.0')
                  .having((i) => i.latestVersion, 'latestVersion', '1.10.0')
                  .having((i) => i.whatsNew, 'whatsNew', 'Big update'),
            ),
          ),
        ).called(1);
      });
    });

    group('maybeEnqueueWhatsNew', () {
      const version = '2.1.0';

      test('should set firstAppVersion and not enqueue when firstAppVersion is null', () {
        // Arrange
        when(mockAppFlagsRepository.firstAppVersion).thenReturn(null);

        // Act
        policies.maybeEnqueueWhatsNew();

        // Assert
        verify(mockAppFlagsRepository.setFirstAppVersion(version)).called(1);
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when firstAppVersion matches version', () {
        // Arrange
        when(mockAppFlagsRepository.firstAppVersion).thenReturn(version);

        // Act
        policies.maybeEnqueueWhatsNew();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
        verifyNever(mockAppFlagsRepository.setFirstAppVersion(any));
      });

      test('should not enqueue when showWhatsNewDialog is false', () {
        // Arrange
        when(mockAppFlagsRepository.firstAppVersion).thenReturn('0.9.0');
        when(mockAppFlagsRepository.showWhatsNewDialog(version)).thenReturn(false);

        // Act
        policies.maybeEnqueueWhatsNew();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should enqueue WhatsNewDialogIntent when showWhatsNewDialog is true and firstAppVersion differs', () {
        // Arrange
        when(mockAppFlagsRepository.firstAppVersion).thenReturn('0.9.0');
        when(mockAppFlagsRepository.showWhatsNewDialog(version)).thenReturn(true);

        // Act
        policies.maybeEnqueueWhatsNew();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(
              isA<WhatsNewDialogIntent>().having((i) => i.version, 'version', version),
            ),
          ),
        ).called(1);
      });
    });

    group('maybeEnqueueAppSurvey', () {
      test('should persist survey number and not enqueue when lastFeedbackSurveyNumber is -1', () {
        // Arrange
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 5,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'x',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));
        when(mockAppFlagsRepository.lastFeedbackSurveyNumber).thenReturn(-1);
        when(mockAppFlagsRepository.feedbackSurveyOpenCountVersion).thenReturn(-1);
        when(mockAppFlagsRepository.feedbackSurveyOpenCount).thenReturn(0);

        // Act
        policies.maybeEnqueueAppSurvey();

        // Assert
        verify(mockAppFlagsRepository.setLastFeedbackSurveyNumber(4)).called(1);
        // First open at this survey version only counts toward the open-count
        // threshold (_kFeedbackSurveyMinOpens = 3); it shouldn't enqueue yet.
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when current survey number is not greater than last', () {
        // Arrange
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 5,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'x',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));
        when(mockAppFlagsRepository.lastFeedbackSurveyNumber).thenReturn(5);

        // Act
        policies.maybeEnqueueAppSurvey();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should enqueue FeedbackSurveyIntent when current survey number is greater than last', () {
        // Arrange
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 6,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'x',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));
        when(mockAppFlagsRepository.lastFeedbackSurveyNumber).thenReturn(5);
        // Simulate this being the 3rd app open while survey 6 is pending, so
        // the open-count threshold (_kFeedbackSurveyMinOpens = 3) is met.
        when(mockAppFlagsRepository.feedbackSurveyOpenCountVersion).thenReturn(6);
        when(mockAppFlagsRepository.feedbackSurveyOpenCount).thenReturn(2);

        // Act
        policies.maybeEnqueueAppSurvey();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(
              isA<FeedbackSurveyIntent>().having((i) => i.surveyNumber, 'surveyNumber', 6),
            ),
          ),
        ).called(1);
      });
    });
    group('maybeEnqueueYearInReview', () {
      late List<MunroCompletion> sampleCompletions;

      setUp(() {
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'x',
          groupFilterNewIcon: true,
          yearInReviewYear: 2026,
          stravaConnectEnabled: true,
        ));
        when(mockAppFlagsRepository.hasShownYearInReviewPrompt(any)).thenReturn(false);

        sampleCompletions = [
          MunroCompletion(userId: 'user', munroId: 1, dateTimeCompleted: DateTime(2026, 3, 1)),
          MunroCompletion(userId: 'user', munroId: 2, dateTimeCompleted: DateTime(2026, 7, 10)),
        ];
      });

      test('should enqueue YearInReviewOverlayIntent when eligible', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2026, 12, 15));

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(isA<YearInReviewOverlayIntent>().having((i) => i.year, 'year', 2026)),
          ),
        ).called(1);
      });

      test('should use the year from remote config', () {
        // Arrange
        when(mockRemoteConfigState.config).thenReturn(const RemoteConfig(
          feedbackSurveyNumber: 1,
          latestAppVersion: '1.0.0',
          hardUpdateBuildNumber: 0,
          whatsNew: 'x',
          groupFilterNewIcon: true,
          yearInReviewYear: 2025,
          stravaConnectEnabled: true,
        ));
        final completions2025 = [
          MunroCompletion(userId: 'user', munroId: 1, dateTimeCompleted: DateTime(2025, 3, 1)),
          MunroCompletion(userId: 'user', munroId: 2, dateTimeCompleted: DateTime(2025, 4, 1)),
        ];

        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: completions2025, now: DateTime(2025, 12, 20));

        // Assert
        verify(mockAppFlagsRepository.hasShownYearInReviewPrompt(2025)).called(1);
        verify(
          mockOverlayIntentState.enqueue(
            argThat(isA<YearInReviewOverlayIntent>().having((i) => i.year, 'year', 2025)),
          ),
        ).called(1);
      });

      test('should enqueue on the first day of the window', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2026, 12, 1));

        // Assert
        verify(mockOverlayIntentState.enqueue(any)).called(1);
      });

      test('should enqueue in January of the following year', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2027, 1, 15));

        // Assert
        verify(mockOverlayIntentState.enqueue(any)).called(1);
      });

      test('should not enqueue before the window opens', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2026, 11, 30, 23, 59));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue after the window closes', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2027, 2, 1));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when the prompt has already been shown this year', () {
        // Arrange
        when(mockAppFlagsRepository.hasShownYearInReviewPrompt(2026)).thenReturn(true);

        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: sampleCompletions, now: DateTime(2026, 12, 15));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when there is no logged in user', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: null, munroCompletions: sampleCompletions, now: DateTime(2026, 12, 15));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when munro completions are null', () {
        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: null, now: DateTime(2026, 12, 15));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue with fewer than 2 completions this year', () {
        // Arrange
        final completions = [
          MunroCompletion(userId: 'user', munroId: 1, dateTimeCompleted: DateTime(2026, 3, 1)),
          MunroCompletion(userId: 'user', munroId: 2, dateTimeCompleted: DateTime(2025, 3, 1)),
          MunroCompletion(userId: 'user', munroId: 3, dateTimeCompleted: DateTime(2025, 4, 1)),
        ];

        // Act
        policies.maybeEnqueueYearInReview(userId: 'user', munroCompletions: completions, now: DateTime(2026, 12, 15));

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });
    });

    group('maybeEnqueueStravaConnect', () {
      setUp(() {
        when(mockAuthState.currentUserId).thenReturn('user');
        when(mockAppFlagsRepository.showStravaConnect).thenReturn(true);
        when(mockAppFlagsRepository.setShowStravaConnect(any)).thenAnswer((_) async {});
      });

      test('offers Strava to a user who is not connected', () async {
        await policies.maybeEnqueueStravaConnect();

        verify(mockOverlayIntentState.enqueue(any)).called(1);
      });

      test('never offers it to a connected user', () async {
        stravaConnections.connection = StravaConnection(connectedAt: DateTime(2026));

        await policies.maybeEnqueueStravaConnect();

        verifyNever(mockOverlayIntentState.enqueue(any));
        verify(mockAppFlagsRepository.setShowStravaConnect(false)).called(1);
      });

      test('waits for a later launch when the connection cannot be read', () async {
        stravaConnections.fails = true;

        await policies.maybeEnqueueStravaConnect();

        verifyNever(mockOverlayIntentState.enqueue(any));
        verifyNever(mockAppFlagsRepository.setShowStravaConnect(any));
      });
    });

    group('maybeEnqueueStravaActivity', () {
      test('should do nothing when Strava is disabled', () async {
        when(mockRemoteConfigState.config).thenReturn(RemoteConfig.defaultConfig);
        when(mockAuthState.currentUserId).thenReturn('user-123');

        await policies.maybeEnqueueStravaActivity();

        verifyNever(mockMunroMatchesRepository.getUsersPendingActivityReviews(userId: anyNamed('userId')));
      });

      test('should not enqueue when there is no logged in user', () async {
        // Arrange
        when(mockAuthState.currentUserId).thenReturn(null);

        // Act
        await policies.maybeEnqueueStravaActivity();

        // Assert
        verifyNever(mockMunroMatchesRepository.getUsersPendingActivityReviews(userId: anyNamed('userId')));
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should not enqueue when there are no pending matches', () async {
        // Arrange
        when(mockAuthState.currentUserId).thenReturn('user-123');
        when(mockMunroMatchesRepository.getUsersPendingActivityReviews(userId: 'user-123')).thenAnswer((_) async => []);

        // Act
        await policies.maybeEnqueueStravaActivity();

        // Assert
        verifyNever(mockOverlayIntentState.enqueue(any));
      });

      test('should enqueue StravaReviewActivityIntent when there are pending matches', () async {
        // Arrange
        when(mockAuthState.currentUserId).thenReturn('user-123');
        when(mockMunroMatchesRepository.getUsersPendingActivityReviews(userId: 'user-123')).thenAnswer(
          (_) async => [
            PendingActivityReview(
              activity: StravaActivity(
                id: 1,
                activityType: 'Hike',
                name: 'Morning hike',
                startDate: DateTime(2026, 6, 1),
              ),
              matches: [
                MunroMatch(id: '1', munroId: 1, stravaActivityId: 1),
              ],
            ),
          ],
        );

        // Act
        await policies.maybeEnqueueStravaActivity();

        // Assert
        verify(
          mockOverlayIntentState.enqueue(
            argThat(isA<StravaReviewActivityIntent>()),
          ),
        ).called(1);
      });
    });
  });
}
