import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart' show ReadContext;
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class DoubleTapLike extends StatefulWidget {
  final VoidCallback onDoubleTap;
  final Widget child;
  const DoubleTapLike({
    super.key,
    required this.onDoubleTap,
    required this.child,
  });

  @override
  State<DoubleTapLike> createState() => _DoubleTapLikeState();
}

class _DoubleTapLikeState extends State<DoubleTapLike> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: context.motion.celebrate,
  );
  late final Animation<double> _scale = TweenSequence<double>(
    [
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.6, end: 1).chain(CurveTween(curve: context.motion.emphasised)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.15).chain(CurveTween(curve: context.motion.emphasised)),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.15, end: 0.8).chain(CurveTween(curve: context.motion.exit)),
        weight: 20,
      ),
    ],
  ).animate(_controller);
  late final Animation<double> _opacity = TweenSequence<double>(
    [
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0.0),
        weight: 20,
      ),
    ],
  ).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: () {
        widget.onDoubleTap();
        context.read<AppHaptics>().light();
        _controller.forward(from: 0);
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          IgnorePointer(
            child: FadeTransition(
              opacity: _opacity,
              child: ScaleTransition(
                scale: _scale,
                child: const Icon(
                  PhosphorIconsFill.heart,
                  size: 100,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black38)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
