import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

import 'year_in_review_state_test.mocks.dart';

Munro _munro(int id) => Munro(
      id: id,
      name: 'Munro $id',
      extra: '',
      area: 'Cairngorms',
      meters: 1000,
      section: '',
      region: '',
      feet: 3281,
      lat: 0,
      lng: 0,
      link: '',
      description: '',
      pictureURL: '',
      startingPointURL: '',
      commonlyClimbedWith: [],
      totalSummitCount: 0,
    );

const _community = YearInReviewCommunity(
  year: 2025,
  postsCount: 3,
  photosCount: 5,
  reviewsCount: 1,
  likesReceived: 12,
  commentsReceived: 2,
  newFollowers: 4,
  communityClimbers: 900,
  communitySummits: 12000,
  communityTopMunroId: 2,
  userSummits: 2,
  percentile: 75,
);

@GenerateMocks([
  YearInReviewRepository,
  UserAchievementsRepository,
  UserState,
  MunroCompletionState,
  MunroState,
  Analytics,
  Logger,
])
void main() {
  late MockYearInReviewRepository mockYearInReviewRepository;
  late MockUserAchievementsRepository mockUserAchievementsRepository;
  late MockUserState mockUserState;
  late MockMunroCompletionState mockMunroCompletionState;
  late MockMunroState mockMunroState;
  late MockAnalytics mockAnalytics;
  late MockLogger mockLogger;
  late YearInReviewState state;

  setUp(() {
    mockYearInReviewRepository = MockYearInReviewRepository();
    mockUserAchievementsRepository = MockUserAchievementsRepository();
    mockUserState = MockUserState();
    mockMunroCompletionState = MockMunroCompletionState();
    mockMunroState = MockMunroState();
    mockAnalytics = MockAnalytics();
    mockLogger = MockLogger();

    state = YearInReviewState(
      mockYearInReviewRepository,
      mockUserAchievementsRepository,
      mockUserState,
      mockMunroCompletionState,
      mockMunroState,
      mockAnalytics,
      mockLogger,
    );

    when(mockUserState.currentUser).thenReturn(AppUser(uid: 'user', displayName: 'Test User'));
    when(mockMunroState.munroList).thenReturn([_munro(1), _munro(2)]);
    when(mockMunroCompletionState.status).thenReturn(MunroCompletionsStatus.loaded);
    when(mockMunroCompletionState.munroCompletions).thenReturn([
      MunroCompletion(userId: 'user', munroId: 1, dateTimeCompleted: DateTime(2025, 5, 1)),
      MunroCompletion(userId: 'user', munroId: 2, dateTimeCompleted: DateTime(2025, 6, 1)),
    ]);
    when(mockUserAchievementsRepository.getUserAchievements(userId: anyNamed('userId'))).thenAnswer((_) async => []);
    when(mockAnalytics.track(any, props: anyNamed('props'))).thenAnswer((_) async {});
  });

  group('YearInReviewState', () {
    test('initial state', () {
      expect(state.status, YearInReviewStatus.initial);
      expect(state.review, isNull);
      expect(state.slides, isEmpty);
    });

    test('load builds the review and includes community slides', () async {
      when(mockYearInReviewRepository.getCommunityStats(year: 2025)).thenAnswer((_) async => _community);

      await state.load(year: 2025);

      expect(state.status, YearInReviewStatus.loaded);
      expect(state.review!.totalSummits, 2);
      expect(state.community, _community);
      expect(state.communityTopMunro!.id, 2);
      expect(state.slides.first, YearInReviewSlide.intro);
      expect(state.slides, contains(YearInReviewSlide.social));
      expect(state.slides, contains(YearInReviewSlide.community));
      expect(state.slides, isNot(contains(YearInReviewSlide.challenge)));
      expect(state.slides.last, YearInReviewSlide.summary);
      verify(mockAnalytics.track(AnalyticsEvent.yearInReviewOpened, props: anyNamed('props'))).called(1);
    });

    test('still loads when the community RPC fails', () async {
      when(mockYearInReviewRepository.getCommunityStats(year: 2025)).thenThrow(Exception('rpc failed'));

      await state.load(year: 2025);

      expect(state.status, YearInReviewStatus.loaded);
      expect(state.community, isNull);
      expect(state.slides, isNot(contains(YearInReviewSlide.social)));
      expect(state.slides, isNot(contains(YearInReviewSlide.community)));
      verify(mockLogger.error(any, stackTrace: anyNamed('stackTrace'))).called(1);
    });

    testWidgets('gives up on slow community stats and still loads', (tester) async {
      when(mockYearInReviewRepository.getCommunityStats(year: 2025)).thenAnswer(
        (_) => Future.delayed(const Duration(seconds: 30), () => _community),
      );

      final loading = state.load(year: 2025);
      await tester.pump(YearInReviewState.communityTimeout + const Duration(milliseconds: 1));
      await loading;

      expect(state.status, YearInReviewStatus.loaded);
      expect(state.community, isNull);
      expect(state.slides, isNot(contains(YearInReviewSlide.community)));
      verify(mockLogger.info(any)).called(1);
      await tester.pump(const Duration(seconds: 30));
    });

    test('shows only the empty slide when nothing was climbed', () async {
      when(mockYearInReviewRepository.getCommunityStats(year: 2024)).thenAnswer((_) async => null);

      await state.load(year: 2024);

      expect(state.slides, [YearInReviewSlide.empty]);
    });

    test('errors when not logged in', () async {
      when(mockUserState.currentUser).thenReturn(null);

      await state.load(year: 2025);

      expect(state.status, YearInReviewStatus.error);
      verifyNever(mockYearInReviewRepository.getCommunityStats(year: anyNamed('year')));
    });

    test('tracks each slide view once', () async {
      when(mockYearInReviewRepository.getCommunityStats(year: 2025)).thenAnswer((_) async => null);
      await state.load(year: 2025);

      state.setCurrentSlideIndex = 1;
      state.setCurrentSlideIndex = 0;
      state.setCurrentSlideIndex = 1;

      expect(state.currentSlideIndex, 1);
      verify(mockAnalytics.track(AnalyticsEvent.yearInReviewSlideViewed, props: anyNamed('props'))).called(2);
    });
  });
}
