import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/munro_challenge/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

void main() {
  Future<void> pumpStats(WidgetTester tester, {required int goal, required int completedCount}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: MyTheme.lightTheme,
        home: Scaffold(body: ChallengeImpactStats(goal: goal, completedCount: completedCount)),
      ),
    );
  }

  testWidgets('counts the current month as one of the months left', (tester) async {
    final monthsLeft = 13 - DateTime.now().month;

    await pumpStats(tester, goal: 24, completedCount: 0);

    expect(find.text('0 months left'), findsNothing);
    expect(find.text('$monthsLeft ${monthsLeft == 1 ? 'month' : 'months'} left'), findsOneWidget);
    expect(find.text('${(24 / monthsLeft).ceil()} per month'), findsOneWidget);
  });

  testWidgets('uses the singular when one munro is left', (tester) async {
    await pumpStats(tester, goal: 5, completedCount: 4);

    expect(find.text('1 munro to go'), findsOneWidget);
  });

  testWidgets('hides the required pace once the goal is achieved', (tester) async {
    await pumpStats(tester, goal: 5, completedCount: 6);

    expect(find.text('0 munros to go'), findsOneWidget);
    expect(find.text('Goal already achieved!'), findsOneWidget);
    expect(find.textContaining('per month'), findsNothing);
  });
}
