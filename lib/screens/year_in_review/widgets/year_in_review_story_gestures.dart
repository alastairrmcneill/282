import 'package:material_ui/material_ui.dart';

class YearInReviewStoryGestures extends StatelessWidget {
  final Widget child;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onHoldStart;
  final VoidCallback onHoldEnd;

  const YearInReviewStoryGestures({
    super.key,
    required this.child,
    required this.onBack,
    required this.onForward,
    required this.onHoldStart,
    required this.onHoldEnd,
  });

  static const double backZoneFraction = 0.3;

  // Touching down pauses straight away; a quick release is a tap, a long one just resumes.
  // Buttons inside a slide win the gesture arena, so they still work normally.
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => onHoldStart(),
      onTapUp: (details) {
        onHoldEnd();
        final width = MediaQuery.sizeOf(context).width;
        details.globalPosition.dx < width * backZoneFraction ? onBack() : onForward();
      },
      onTapCancel: onHoldEnd,
      onLongPressStart: (_) => onHoldStart(),
      onLongPressEnd: (_) => onHoldEnd(),
      onLongPressCancel: onHoldEnd,
      child: child,
    );
  }
}
