import 'package:material_ui/material_ui.dart';

/// Fades and slides its child up into place after [delay].
class YearInReviewEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset offset;
  const YearInReviewEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.15),
  });

  @override
  State<YearInReviewEntrance> createState() => _YearInReviewEntranceState();
}

class _YearInReviewEntranceState extends State<YearInReviewEntrance> with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 550);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.delay + _duration,
  )..forward();

  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / _controller.duration!.inMilliseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween(begin: widget.offset, end: Offset.zero).animate(_animation),
        child: widget.child,
      ),
    );
  }
}
