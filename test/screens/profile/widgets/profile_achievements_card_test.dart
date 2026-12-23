import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/profile/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

import 'profile_achievements_card_test.mocks.dart';

@GenerateNiceMocks([MockSpec<AchievementsState>()])
void main() {
  testWidgets('does not attach to the primary scroll controller', (tester) async {
    final achievementsState = MockAchievementsState();
    when(achievementsState.achievements).thenReturn([]);
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AchievementsState>.value(
        value: achievementsState,
        child: MaterialApp(
          theme: MyTheme.lightTheme,
          home: PrimaryScrollController(
            controller: controller,
            child: const Scaffold(body: ProfileAchievementsCard()),
          ),
        ),
      ),
    );

    expect(find.byType(GridView), findsOneWidget);
    expect(controller.hasClients, false);
  });
}
