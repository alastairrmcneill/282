import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_slide_durations.dart';
import 'package:two_eight_two/screens/year_in_review/year_in_review_screen.dart';

import 'year_in_review_slides_test.mocks.dart';

Munro _munro(int id, String area, int meters) => Munro(
      id: id,
      name: 'Sgurr na Ciche Munro Number $id',
      extra: '',
      area: area,
      meters: meters,
      section: '',
      region: '',
      feet: (meters * 3.28084).round(),
      lat: 0,
      lng: 0,
      link: '',
      description: '',
      pictureURL: '',
      startingPointURL: '',
      commonlyClimbedWith: [],
      totalSummitCount: 0,
    );

@GenerateMocks([
  YearInReviewRepository,
  UserAchievementsRepository,
  UserState,
  MunroCompletionState,
  MunroState,
  SettingsState,
  ShareState,
  Analytics,
  Logger,
])
void main() {
  const areas = ['Fort William', 'Cairngorms', 'Loch Lomond', 'Kintail', 'Perthshire', 'Torridon'];
  final munros = List.generate(60, (i) => _munro(i + 1, areas[i % areas.length], 914 + i * 7));

  late MockUserState userState;

  Future<YearInReviewState> buildState({bool withCommunity = true, bool withCompletions = true}) async {
    final yearRepo = MockYearInReviewRepository();
    final achievementsRepo = MockUserAchievementsRepository();
    userState = MockUserState();
    final completionState = MockMunroCompletionState();
    final munroState = MockMunroState();
    final analytics = MockAnalytics();

    when(userState.currentUser).thenReturn(AppUser(uid: 'u', firstName: 'Alexandria', displayName: 'Alexandria Test'));
    when(munroState.munroList).thenReturn(munros);
    when(completionState.status).thenReturn(MunroCompletionsStatus.loaded);
    when(completionState.munroCompletions).thenReturn(
      withCompletions
          ? List.generate(
              45,
              (i) => MunroCompletion(
                userId: 'u',
                munroId: i + 1,
                postId: 'p${i ~/ 4}',
                dateTimeCompleted: DateTime(2026, (i % 12) + 1, (i % 4) + 1),
                completionDuration: const Duration(hours: 7, minutes: 15),
              ),
            )
          : [],
    );
    when(achievementsRepo.getUserAchievements(userId: anyNamed('userId'))).thenAnswer(
      (_) async => [
        Achievement(
          userId: 'u',
          achievementId: 'annualGoal2026',
          dateTimeCreated: DateTime(2026),
          name: 'Munro Challenge 2026',
          description: '',
          type: AchievementTypes.annualGoal,
          criteriaValue: '2026',
          annualTarget: 50,
          progress: 45,
          completed: false,
        ),
      ],
    );
    when(yearRepo.getCommunityStats(year: anyNamed('year'))).thenAnswer(
      (_) async => withCommunity
          ? const YearInReviewCommunity(
              year: 2026,
              postsCount: 120,
              photosCount: 340,
              reviewsCount: 18,
              likesReceived: 1250,
              commentsReceived: 87,
              newFollowers: 64,
              communityClimbers: 1250,
              communitySummits: 14500,
              communityTopMunroId: 3,
              userSummits: 45,
              percentile: 92,
            )
          : null,
    );
    when(analytics.track(any, props: anyNamed('props'))).thenAnswer((_) async {});

    final state = YearInReviewState(
      yearRepo,
      achievementsRepo,
      userState,
      completionState,
      munroState,
      analytics,
      MockLogger(),
    );
    await state.load(year: 2026);
    return state;
  }

  const smallPhone = Size(320, 568);
  const typicalPhone = Size(390, 844);

  // Long enough for each slide's entry animations, shorter than any slide's timer.
  const settle = Duration(milliseconds: 1500);
  const pageTurn = Duration(milliseconds: 400);
  final introDuration = YearInReviewSlideDurations.of(YearInReviewSlide.intro);

  // One big pump() is a single frame, which a running AnimationController sees as no time
  // at all when it has just (re)started. Step frame by frame like a real device instead.
  Future<void> elapse(WidgetTester tester, Duration duration) async {
    const frame = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < duration; t += frame) {
      await tester.pump(frame);
    }
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    YearInReviewState state, {
    Brightness brightness = Brightness.light,
    bool accessibleNavigation = false,
    Size size = smallPhone,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = MockSettingsState();
    when(settings.metricHeight).thenReturn(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<YearInReviewState>.value(value: state),
          ChangeNotifierProvider<UserState>.value(value: userState),
          ChangeNotifierProvider<SettingsState>.value(value: settings),
          ChangeNotifierProvider<ShareState>.value(value: MockShareState()),
          Provider<Logger>.value(value: MockLogger()),
          Provider<Analytics>.value(value: MockAnalytics()),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(accessibleNavigation: accessibleNavigation),
            child: child!,
          ),
          home: const YearInReviewScreen(year: 2026),
        ),
      ),
    );
    await tester.pump();
    await elapse(tester, settle);
  }

  Future<void> tapAt(WidgetTester tester, double x) async {
    await tester.tapAt(Offset(x, 400));
    await tester.pump();
    await elapse(tester, pageTurn);
  }

  for (final brightness in Brightness.values) {
    testWidgets('every slide renders without overflow on a small phone (${brightness.name})', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, brightness: brightness);

      expect(state.slides.length, 10);
      for (int i = 0; i < state.slides.length; i++) {
        expect(tester.takeException(), isNull, reason: 'slide ${state.slides[i].name}');
        if (i < state.slides.length - 1) {
          await tester.drag(find.byType(PageView), const Offset(-400, 0));
          await tester.pump();
          await tester.pump(settle);
        }
      }
      expect(state.currentSlideIndex, state.slides.length - 1);
      expect(find.text('Share my year'), findsOneWidget);
    });
  }

  // Timer behaviour doesn't depend on width; the small-phone layout is covered above.
  group('story timer', () {
    testWidgets('moves to the next slide when the timer runs out', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      await elapse(tester, introDuration - settle - const Duration(milliseconds: 200));
      expect(state.currentSlideIndex, 0);

      await elapse(tester, const Duration(milliseconds: 400) + pageTurn);
      expect(state.currentSlideIndex, 1);
    });

    testWidgets('press and hold pauses, releasing resumes', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      final hold = await tester.startGesture(const Offset(195, 400));
      await elapse(tester, const Duration(seconds: 20));
      expect(state.currentSlideIndex, 0);

      await hold.up();
      await elapse(tester, introDuration + pageTurn);
      expect(state.currentSlideIndex, 1);
    });

    testWidgets('tapping the right side goes forward and the left side goes back', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      await tapAt(tester, 350);
      expect(state.currentSlideIndex, 1);

      await tapAt(tester, 350);
      expect(state.currentSlideIndex, 2);

      await tapAt(tester, 40);
      expect(state.currentSlideIndex, 1);
    });

    testWidgets('tapping back on the first slide restarts its timer', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      await elapse(tester, const Duration(seconds: 2));
      await tapAt(tester, 40);
      expect(state.currentSlideIndex, 0);

      // Without the restart the intro would have moved on by now.
      await elapse(tester, introDuration - pageTurn - const Duration(milliseconds: 300));
      expect(state.currentSlideIndex, 0);

      await elapse(tester, const Duration(milliseconds: 600) + pageTurn);
      expect(state.currentSlideIndex, 1);
    });

    testWidgets('swiping to a slide restarts the timer for that slide', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      await elapse(tester, introDuration - settle - const Duration(milliseconds: 500));
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pump();
      await elapse(tester, settle);
      expect(state.currentSlideIndex, 1);

      final secondDuration = YearInReviewSlideDurations.of(state.slides[1]);
      await elapse(tester, secondDuration - settle - const Duration(milliseconds: 300));
      expect(state.currentSlideIndex, 1);
    });

    testWidgets('plays through every slide and stops on the last one', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, size: typicalPhone);

      final total = state.slides.fold(Duration.zero, (sum, slide) => sum + YearInReviewSlideDurations.of(slide));
      await elapse(tester, total + const Duration(seconds: 5));
      expect(state.currentSlideIndex, state.slides.length - 1);

      await tapAt(tester, 350);
      expect(state.currentSlideIndex, state.slides.length - 1);
      expect(find.text('Share my year'), findsOneWidget);
    });

    testWidgets('does not auto-advance for screen reader users', (tester) async {
      final state = await buildState();
      await pumpScreen(tester, state, accessibleNavigation: true, size: typicalPhone);

      await elapse(tester, const Duration(seconds: 30));
      expect(state.currentSlideIndex, 0);

      await tapAt(tester, 350);
      expect(state.currentSlideIndex, 1);
    });
  });

  testWidgets('empty year shows the empty slide', (tester) async {
    final state = await buildState(withCompletions: false, withCommunity: false);
    await pumpScreen(tester, state, brightness: Brightness.light);

    expect(find.text('No summits logged in 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
