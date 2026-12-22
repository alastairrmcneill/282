import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class SlideUpReveal extends StatefulWidget {
  final Widget? child;
  const SlideUpReveal({super.key, required this.child});

  @override
  State<SlideUpReveal> createState() => _SlideUpRevealState();
}

class _SlideUpRevealState extends State<SlideUpReveal> {
  // Kept after the child goes null so there is content while it slides down
  late Widget? _shownChild = widget.child;

  @override
  void didUpdateWidget(SlideUpReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != null) _shownChild = widget.child;
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final visible = widget.child != null;

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 1),
        duration: visible ? motion.slow : motion.base,
        curve: visible ? motion.standard : motion.exit,
        onEnd: () {
          if (!visible && _shownChild != null) setState(() => _shownChild = null);
        },
        child: _shownChild ?? const SizedBox.shrink(),
      ),
    );
  }
}
