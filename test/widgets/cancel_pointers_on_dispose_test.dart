import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:two_eight_two/widgets/cancel_pointers_on_dispose.dart';

void main() {
  final panel = SlidingUpPanel(
    minHeight: 100,
    maxHeight: 500,
    panelBuilder: (controller) => ListView(controller: controller),
  );

  Future<void> removePanelMidDrag(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(MaterialApp(home: child));
    final gesture = await tester.startGesture(tester.getBottomLeft(find.byType(SlidingUpPanel)) + const Offset(50, -50));
    await gesture.moveBy(const Offset(0, -30));
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await gesture.moveBy(const Offset(0, -30));
    await gesture.up();
  }

  testWidgets('SlidingUpPanel alone crashes when removed mid-drag', (tester) async {
    final errors = <Object>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exception);
    await removePanelMidDrag(tester, panel);
    FlutterError.onError = originalOnError;

    // Release builds skip this assertion and hit the null check seen in Sentry.
    expect(errors.first.toString(), contains('called after AnimationController.dispose()'));
  });

  testWidgets('removing the panel mid-drag does not crash', (tester) async {
    await removePanelMidDrag(tester, CancelPointersOnDispose(child: panel));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging still opens the panel', (tester) async {
    final controller = PanelController();
    await tester.pumpWidget(
      MaterialApp(
        home: CancelPointersOnDispose(
          child: SlidingUpPanel(
            controller: controller,
            minHeight: 100,
            maxHeight: 500,
            panelBuilder: (sc) => ListView(controller: sc),
          ),
        ),
      ),
    );
    await tester.dragFrom(
      tester.getBottomLeft(find.byType(SlidingUpPanel)) + const Offset(50, -50),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(controller.isPanelOpen, isTrue);
  });
}
