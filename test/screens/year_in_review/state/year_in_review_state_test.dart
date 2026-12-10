import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

import 'year_in_review_state_test.mocks.dart';

// Generate mocks
@GenerateMocks([
  YearInReviewRepository,
  MunroCompletionState,
  MunroState,
  AchievementsState,
  Analytics,
  Logger,
])
void main() {
  late MockYearInReviewRepository mockYearInReviewRepository;
  late MockMunroCompletionState mockMunroCompletionState;
  late MockMunroState mockMunroState;
  late MockAchievementsState mockAchievementsState;
  late MockAnalytics mockAnalytics;
  late MockLogger mockLogger;
  late YearInReviewState yearInReviewState;

  late List<Munro> sampleMunros;
  late List<MunroCompletion> sampleCompletions;
  late YearInReviewCommunity sampleCommunity;

  const year = 2026;

  Munro buildMunro(int id, String name, {required String area, required int meters}) => Munro(
        id: id,
        name: name,
        extra: null,
        area: area,
        meters: meters,
        section: '1',
        region: 'Region',
        feet: (meters * 3.28084).toInt(),
        lat: 0,
        lng: 0,
        link: '',
        description: '',
        pictureURL: '',
        startingPointURL: '',
        commonlyClimbedWith: [],
        totalSummitCount: 0,
      );

  setUp(() {
    // Sample munro data for testing
    sampleMunros = [
      buildMunro(1, 'Ben Macdui', area: 'Cairngorms', meters: 1309),
      buildMunro(2, 'Cairn Gorm', area: 'Cairngorms', meters: 1245),
      buildMunro(3, 'Ben Nevis', area: 'Lochaber', meters: 1345),
    ];

    // Two climbs on one day in March, one in July, plus a repeat of a munro climbed last year
    sampleCompletions = [
      MunroCompletion(userId: 'currentUser', munroId: 3, dateTimeCompleted: DateTime(2025, 8, 1)),
      MunroCompletion(userId: 'currentUser', munroId: 1, dateTimeCompleted: DateTime(2026, 3, 1, 9)),
      MunroCompletion(userId: 'currentUser', munroId: 2, dateTimeCompleted: DateTime(2026, 3, 1, 14)),
      MunroCompletion(userId: 'currentUser', munroId: 3, dateTimeCompleted: DateTime(2026, 7, 10)),
    ];

    sampleCommunity = YearInReviewCommunity(
      totalMunrosClimbed: 12345,
      percentile: 80,
      climberCount: 678,
      mostClimbedMunroId: 3,
    );

    mockYearInReviewRepository = MockYearInReviewRepository();
    mockMunroCompletionState = MockMunroCompletionState();
    mockMunroState = MockMunroState();
    mockAchievementsState = MockAchievementsState();
    mockAnalytics = MockAnalytics();
    mockLogger = MockLogger();
    yearInReviewState = YearInReviewState(
      mockYearInReviewRepository,
      mockMunroCompletionState,
      mockMunroState,
      mockAchievementsState,
      mockAnalytics,
      mockLogger,
    );

    // Default mock behavior
    when(mockMunroState.munroList).thenReturn(sampleMunros);
    when(mockMunroCompletionState.munroCompletions).thenReturn(sampleCompletions);
    when(mockAchievementsState.achievements).thenReturn([]);
  });

  group('YearInReviewState', () {
    group('Initial State', () {
      test('should have correct initial values', () {
        expect(yearInReviewState.status, YearInReviewStatus.initial);
        expect(yearInReviewState.error, isA<Error>());
        expect(yearInReviewState.yearInReview, isNull);
        expect(yearInReviewState.year, 0);
      });

      test('should listen for munro completion changes', () {
        verify(mockMunroCompletionState.addListener(any)).called(1);
      });
    });

    group('load', () {
      test('should load year in review successfully', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.loaded);
        expect(yearInReviewState.yearInReview, isNotNull);
        expect(yearInReviewState.year, year);
        expect(yearInReviewState.yearInReview!.year, year);
        expect(yearInReviewState.yearInReview!.munrosClimbedThisYear, 3);
        expect(yearInReviewState.yearInReview!.newMunrosThisYear, 2);
        expect(yearInReviewState.yearInReview!.daysInTheHills, 2);
        expect(yearInReviewState.yearInReview!.community, sampleCommunity);
        expect(yearInReviewState.yearInReview!.communityMostClimbedMunro?.name, 'Ben Nevis');
        verify(mockYearInReviewRepository.getCommunityStats(year)).called(1);
        verifyNever(mockLogger.error(any, error: anyNamed('error'), stackTrace: anyNamed('stackTrace')));
      });

      test('should track analytics event on successful load', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);

        // Act
        await yearInReviewState.load(year);

        // Assert
        verify(mockAnalytics.track(
          AnalyticsEvent.yearInReviewLoad,
          props: {
            AnalyticsProp.year: year,
            AnalyticsProp.munrosClimbedThisYear: 3,
          },
        )).called(1);
      });

      test('should include annual goal from achievements', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);
        when(mockAchievementsState.achievements).thenReturn([
          Achievement(
            userId: 'currentUser',
            achievementId: 'annualGoal2026',
            dateTimeCreated: DateTime(2026),
            name: '2026 Challenge',
            description: '',
            type: AchievementTypes.annualGoal,
            criteriaValue: '2026',
            criteriaCount: null,
            annualTarget: 10,
            progress: 3,
            completed: false,
          ),
        ]);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.yearInReview!.annualGoal, 10);
      });

      test('should fall back to empty community stats when repository returns null', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => null);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.loaded);
        expect(yearInReviewState.yearInReview!.community.totalMunrosClimbed, 0);
        expect(yearInReviewState.yearInReview!.community.percentile, isNull);
        expect(yearInReviewState.yearInReview!.community.climberCount, 0);
        expect(yearInReviewState.yearInReview!.community.mostClimbedMunroId, isNull);
        expect(yearInReviewState.yearInReview!.communityMostClimbedMunro, isNull);
        verifyNever(mockLogger.error(any, error: anyNamed('error'), stackTrace: anyNamed('stackTrace')));
      });

      test('should still load when community stats fail', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenThrow(Exception('Network error'));

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.loaded);
        expect(yearInReviewState.yearInReview!.community.totalMunrosClimbed, 0);
        verify(mockLogger.error(
          'Error loading year in review community stats',
          error: anyNamed('error'),
          stackTrace: anyNamed('stackTrace'),
        )).called(1);
      });

      test('should set status to empty when no munros were climbed in the year', () async {
        // Arrange
        when(mockMunroCompletionState.munroCompletions).thenReturn([
          MunroCompletion(userId: 'currentUser', munroId: 1, dateTimeCompleted: DateTime(2025, 3, 1)),
        ]);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.empty);
        expect(yearInReviewState.year, year);
        expect(yearInReviewState.yearInReview, isNull);
        verifyNever(mockYearInReviewRepository.getCommunityStats(any));
        verifyNever(mockAnalytics.track(any, props: anyNamed('props')));
        verifyNever(mockLogger.error(any, error: anyNamed('error'), stackTrace: anyNamed('stackTrace')));
      });

      test('should handle error during loading', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);
        when(mockAchievementsState.achievements).thenThrow(Exception('Achievements error'));

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.error);
        expect(yearInReviewState.error.message, 'Error loading year in review');
        expect(yearInReviewState.yearInReview, isNull);
        verify(mockLogger.error(
          'Error loading year in review',
          error: anyNamed('error'),
          stackTrace: anyNamed('stackTrace'),
        )).called(1);
        verifyNever(mockAnalytics.track(any, props: anyNamed('props')));
      });

      test('should set status to loading during async operation', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async {
          await Future.delayed(Duration(milliseconds: 100));
          return sampleCommunity;
        });

        // Act
        final future = yearInReviewState.load(year);

        // Assert intermediate state
        expect(yearInReviewState.status, YearInReviewStatus.loading);

        // Wait for completion
        await future;
        expect(yearInReviewState.status, YearInReviewStatus.loaded);
      });
    });

    group('Munro completions changed', () {
      late void Function() onCompletionsChanged;

      setUp(() {
        onCompletionsChanged = verify(mockMunroCompletionState.addListener(captureAny)).captured.single;
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);
      });

      test('should load the review once a climb is logged from the empty state', () async {
        // Arrange
        when(mockMunroCompletionState.munroCompletions).thenReturn([]);
        await yearInReviewState.load(year);
        expect(yearInReviewState.status, YearInReviewStatus.empty);
        when(mockMunroCompletionState.munroCompletions).thenReturn(sampleCompletions);

        // Act
        onCompletionsChanged();
        await untilCalled(mockAnalytics.track(any, props: anyNamed('props')));

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.loaded);
        expect(yearInReviewState.yearInReview!.munrosClimbedThisYear, 3);
      });

      test('should stay empty when the logged climb is not in the review year', () async {
        // Arrange
        when(mockMunroCompletionState.munroCompletions).thenReturn([]);
        await yearInReviewState.load(year);
        when(mockMunroCompletionState.munroCompletions).thenReturn([
          MunroCompletion(userId: 'currentUser', munroId: 1, dateTimeCompleted: DateTime(2025, 3, 1)),
        ]);

        // Act
        onCompletionsChanged();

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.empty);
        verifyNever(mockYearInReviewRepository.getCommunityStats(any));
      });

      test('should not reload when already loaded', () async {
        // Arrange
        await yearInReviewState.load(year);
        clearInteractions(mockYearInReviewRepository);

        // Act
        onCompletionsChanged();

        // Assert
        verifyNever(mockYearInReviewRepository.getCommunityStats(any));
      });
    });

    group('dispose', () {
      test('should stop listening for munro completion changes', () {
        // Act
        yearInReviewState.dispose();

        // Assert
        verify(mockMunroCompletionState.removeListener(any)).called(1);
      });
    });

    group('Setters', () {
      test('setStatus should update status', () {
        yearInReviewState.setStatus = YearInReviewStatus.loading;
        expect(yearInReviewState.status, YearInReviewStatus.loading);
      });

      test('setError should update error and status', () {
        final error = Error(code: 'test', message: 'test error');
        yearInReviewState.setError = error;

        expect(yearInReviewState.status, YearInReviewStatus.error);
        expect(yearInReviewState.error, error);
      });
    });

    group('reset', () {
      test('should reset status and error to initial values', () {
        // Arrange
        yearInReviewState.setError = Error(code: 'test', message: 'test error');

        // Act
        yearInReviewState.reset();

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.initial);
        expect(yearInReviewState.error.message, isEmpty);
      });
    });

    group('Edge Cases', () {
      test('should ignore completions for munros that are not in the munro list', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);
        when(mockMunroCompletionState.munroCompletions).thenReturn([
          ...sampleCompletions,
          MunroCompletion(userId: 'currentUser', munroId: 999, dateTimeCompleted: DateTime(2026, 5, 1)),
        ]);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.yearInReview!.munrosClimbedThisYear, 3);
      });

      test('should handle empty munro completions', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);
        when(mockMunroCompletionState.munroCompletions).thenReturn([]);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.status, YearInReviewStatus.empty);
        expect(yearInReviewState.yearInReview, isNull);
      });

      test('should not set most climbed munro when its id is not in the munro list', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer(
          (_) async => YearInReviewCommunity(
            totalMunrosClimbed: 100,
            percentile: 50,
            climberCount: 10,
            mostClimbedMunroId: 999,
          ),
        );

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(yearInReviewState.yearInReview!.communityMostClimbedMunro, isNull);
      });
    });

    group('ChangeNotifier', () {
      test('should notify listeners when loading', () async {
        // Arrange
        when(mockYearInReviewRepository.getCommunityStats(any)).thenAnswer((_) async => sampleCommunity);

        bool notified = false;
        yearInReviewState.addListener(() => notified = true);

        // Act
        await yearInReviewState.load(year);

        // Assert
        expect(notified, true);
      });

      test('should notify listeners when status changes', () {
        bool notified = false;
        yearInReviewState.addListener(() => notified = true);

        yearInReviewState.setStatus = YearInReviewStatus.loading;

        expect(notified, true);
      });

      test('should notify listeners when error occurs', () {
        bool notified = false;
        yearInReviewState.addListener(() => notified = true);

        yearInReviewState.setError = Error(message: 'test error');

        expect(notified, true);
      });

      test('should notify listeners when resetting', () {
        bool notified = false;
        yearInReviewState.addListener(() => notified = true);

        yearInReviewState.reset();

        expect(notified, true);
      });
    });
  });
}
