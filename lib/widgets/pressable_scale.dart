import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class PressableScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double scale;
  final double pressedOpacity;

  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.96,
    this.pressedOpacity = 0.85,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;
  Offset? _origin;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = _down ? context.motion.fast : context.motion.base;

    return Listener(
      onPointerDown: (event) {
        if (!widget.enabled) return;
        _origin = event.position;
        _set(true);
      },
      onPointerMove: (event) {
        if (_origin != null && (event.position - _origin!).distance > kTouchSlop) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedOpacity(
        opacity: _down ? widget.pressedOpacity : 1,
        duration: duration,
        curve: context.motion.standard,
        child: AnimatedScale(
          scale: _down && !reduceMotion ? widget.scale : 1,
          duration: duration,
          curve: _down ? context.motion.standard : context.motion.emphasised,
          child: widget.child,
        ),
      ),
    );
  }
}
