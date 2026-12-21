import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class NavTabIcon extends StatefulWidget {
  final IconData regular;
  final IconData fill;
  final bool isSelected;

  const NavTabIcon({
    super.key,
    required this.regular,
    required this.fill,
    required this.isSelected,
  });

  @override
  State<NavTabIcon> createState() => _NavTabIconState();
}

class _NavTabIconState extends State<NavTabIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 0.85).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 0.85, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 70,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(NavTabIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    final motion = context.motion;
    if (widget.isSelected && !oldWidget.isSelected && !motion.isReduced) {
      _controller.duration = motion.slow;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;

    return ScaleTransition(
      scale: _scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(widget.regular),
          AnimatedOpacity(
            opacity: widget.isSelected ? 1 : 0,
            duration: motion.base,
            curve: motion.standard,
            child: Icon(widget.fill),
          ),
        ],
      ),
    );
  }
}
