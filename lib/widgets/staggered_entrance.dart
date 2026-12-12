import 'dart:async';

import 'package:material_ui/material_ui.dart';

class StaggeredEntrance extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration delay;
  final int maxStaggered;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.delay = const Duration(milliseconds: 40),
    this.maxStaggered = 10,
  });

  @override
  Widget build(BuildContext context) {
    // Items past the cap are off-screen or too late to be worth waiting for
    if (index >= maxStaggered) return child;
    return _EntranceAnimation(delay: delay * index, child: child);
  }
}

class _EntranceAnimation extends StatefulWidget {
  final Duration delay;
  final Widget child;

  const _EntranceAnimation({required this.delay, required this.child});

  @override
  State<_EntranceAnimation> createState() => _EntranceAnimationState();
}

class _EntranceAnimationState extends State<_EntranceAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.25),
    end: Offset.zero,
  ).animate(_curve);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
