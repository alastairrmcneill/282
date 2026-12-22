import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class LikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;

  const LikeButton({super.key, required this.isLiked, required this.onTap});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.easeIn)),
      weight: 60,
    ),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    context.read<AppHaptics>().light();
    if (!widget.isLiked) {
      _controller.duration = context.motion.base;
      _controller.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        color: Colors.transparent,
        width: 24,
        height: 32,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ScaleTransition(
            scale: _scale,
            child: widget.isLiked
                ? const Icon(PhosphorIconsFill.heart, color: Colors.redAccent, size: 20)
                : const Icon(PhosphorIconsRegular.heart, size: 20),
          ),
        ),
      ),
    );
  }
}
