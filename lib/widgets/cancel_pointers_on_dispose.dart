import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Cancels touches that started on [child] when it leaves the tree.
///
/// Flutter keeps delivering a touch to the widgets it started on, even after
/// they're disposed. SlidingUpPanel doesn't expect that and crashes.
class CancelPointersOnDispose extends StatefulWidget {
  final Widget child;
  const CancelPointersOnDispose({super.key, required this.child});

  @override
  State<CancelPointersOnDispose> createState() => _CancelPointersOnDisposeState();
}

class _CancelPointersOnDisposeState extends State<CancelPointersOnDispose> {
  final Set<int> _activePointers = {};

  @override
  void dispose() {
    _activePointers.forEach(GestureBinding.instance.cancelPointer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) => _activePointers.add(event.pointer),
      onPointerUp: (event) => _activePointers.remove(event.pointer),
      onPointerCancel: (event) => _activePointers.remove(event.pointer),
      child: widget.child,
    );
  }
}
