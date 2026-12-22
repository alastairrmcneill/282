import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:two_eight_two/support/theme.dart';

class DragToDismiss extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final VoidCallback onDismissed;
  final ValueChanged<double> onProgress;

  const DragToDismiss({
    super.key,
    required this.child,
    required this.enabled,
    required this.onDismissed,
    required this.onProgress,
  });

  @override
  State<DragToDismiss> createState() => _DragToDismissState();
}

class _DragToDismissState extends State<DragToDismiss>
    with SingleTickerProviderStateMixin {
  static const double _slop = 10;
  static const double _distanceFraction = 0.15;
  static const double _flingVelocity = 700;

  late final AnimationController _reset = AnimationController(vsync: this);
  final VelocityTracker _velocity = VelocityTracker.withKind(
    PointerDeviceKind.touch,
  );
  final Set<int> _pointers = {};
  Offset _origin = Offset.zero;
  Offset _offset = Offset.zero;
  bool _dragging = false;
  bool _rejected = false;
  double _height = 1;

  double get _progress => (_offset.dy / (_height * 0.4)).clamp(0.0, 1.0);

  @override
  void dispose() {
    _reset.dispose();
    super.dispose();
  }

  void _onDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      _rejected = true;
      if (_dragging) _snapBack();
      return;
    }
    _reset.stop();
    _origin = event.position;
    _offset = Offset.zero;
    _dragging = false;
    _rejected = !widget.enabled;
    _velocity.addPosition(event.timeStamp, event.position);
  }

  void _onMove(PointerMoveEvent event) {
    if (_rejected || _pointers.length != 1) return;
    _velocity.addPosition(event.timeStamp, event.position);
    final delta = event.position - _origin;

    if (!_dragging) {
      if (delta.distance < _slop) return;
      // Horizontal or upward intent belongs to the gallery.
      if (delta.dy <= 0 || delta.dx.abs() > delta.dy) {
        _rejected = true;
        return;
      }
      _dragging = true;
    }

    setState(() => _offset = Offset(delta.dx, delta.dy < 0 ? 0 : delta.dy));
    widget.onProgress(_progress);
  }

  void _onUp(PointerEvent event) {
    _pointers.remove(event.pointer);
    if (!_dragging) return;
    _dragging = false;

    final velocity = _velocity.getVelocity().pixelsPerSecond.dy;
    final shouldDismiss =
        event is PointerUpEvent &&
        (_offset.dy > _height * _distanceFraction || velocity > _flingVelocity);
    if (shouldDismiss) {
      widget.onDismissed();
    } else {
      _snapBack();
    }
  }

  void _snapBack() {
    _dragging = false;
    final start = _offset;
    _reset.duration = context.motion.base;
    final animation = Tween<Offset>(begin: start, end: Offset.zero).animate(
      CurvedAnimation(parent: _reset, curve: context.motion.standard),
    );
    void tick() {
      setState(() => _offset = animation.value);
      widget.onProgress(_progress);
    }

    _reset
      ..addListener(tick)
      ..forward(from: 0).whenComplete(() => _reset.removeListener(tick));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _height = constraints.maxHeight;
        return Listener(
          onPointerDown: _onDown,
          onPointerMove: _onMove,
          onPointerUp: _onUp,
          onPointerCancel: _onUp,
          child: Transform.translate(
            offset: _offset,
            child: Transform.scale(
              scale: 1 - _progress * 0.25,
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}
