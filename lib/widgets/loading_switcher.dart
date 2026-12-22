import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

enum _Phase { content, waiting, skeleton }

class LoadingSwitcher extends StatefulWidget {
  final bool isLoading;
  final Widget skeleton;
  final WidgetBuilder builder;
  final Widget placeholder;
  final Duration delay;
  final Duration minDuration;

  const LoadingSwitcher({
    super.key,
    required this.isLoading,
    required this.skeleton,
    required this.builder,
    this.placeholder = const SizedBox.shrink(),
    this.delay = const Duration(milliseconds: 200),
    this.minDuration = const Duration(milliseconds: 400),
  });

  @override
  State<LoadingSwitcher> createState() => _LoadingSwitcherState();
}

class _LoadingSwitcherState extends State<LoadingSwitcher> {
  late _Phase _phase;
  bool _fadeContent = false;
  Timer? _timer;
  DateTime? _skeletonShownAt;

  @override
  void initState() {
    super.initState();
    _phase = widget.isLoading ? _Phase.waiting : _Phase.content;
    if (widget.isLoading) _startDelay();
  }

  @override
  void didUpdateWidget(LoadingSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading == oldWidget.isLoading) return;
    widget.isLoading ? _onLoadStarted() : _onLoadFinished();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onLoadStarted() {
    _timer?.cancel();
    // A load restarting while the skeleton is still up keeps it up.
    if (_phase == _Phase.skeleton) return;
    _fadeContent = false;
    setState(() => _phase = _Phase.waiting);
    _startDelay();
  }

  void _onLoadFinished() {
    _timer?.cancel();
    switch (_phase) {
      case _Phase.waiting:
        setState(() => _phase = _Phase.content);
      case _Phase.skeleton:
        final remaining = widget.minDuration - DateTime.now().difference(_skeletonShownAt!);
        if (remaining <= Duration.zero) {
          _showContent();
        } else {
          _timer = Timer(remaining, _showContent);
        }
      case _Phase.content:
        break;
    }
  }

  void _startDelay() {
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      _skeletonShownAt = DateTime.now();
      setState(() => _phase = _Phase.skeleton);
    });
  }

  void _showContent() {
    if (!mounted) return;
    setState(() {
      _fadeContent = true;
      _phase = _Phase.content;
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = switch (_phase) {
      _Phase.waiting => widget.placeholder,
      _Phase.skeleton => widget.skeleton,
      _Phase.content => widget.builder(context),
    };

    final shouldFade = _phase == _Phase.skeleton || (_phase == _Phase.content && _fadeContent);
    if (!shouldFade) return KeyedSubtree(key: ValueKey(_phase), child: child);

    return TweenAnimationBuilder<double>(
      key: ValueKey(_phase),
      tween: Tween(begin: 0, end: 1),
      duration: context.motion.base,
      curve: context.motion.standard,
      builder: (context, opacity, child) => Opacity(opacity: opacity, child: child),
      child: child,
    );
  }
}
