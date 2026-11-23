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

  Future<void> pumpScreen(WidgetTester tester, YearInReviewState state, {required Brightness brightness}) async {
    tester.view.physicalSize = const Size(320, 568);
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
          home: const YearInReviewScreen(year: 2026),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
          await tester.pumpAndSettle();
        }
      }
      expect(state.currentSlideIndex, state.slides.length - 1);
      expect(find.text('Share my year'), findsOneWidget);
    });
  }

  testWidgets('empty year shows the empty slide', (tester) async {
    final state = await buildState(withCompletions: false, withCommunity: false);
    await pumpScreen(tester, state, brightness: Brightness.light);

    expect(find.text('No summits logged in 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
