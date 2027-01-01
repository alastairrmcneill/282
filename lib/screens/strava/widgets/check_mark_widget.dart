import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

/// Ringed status icon that pops in once. Defaults to the success check.
class CheckMarkWidget extends StatefulWidget {
  final Color? color;
  final IconData icon;

  const CheckMarkWidget({super.key, this.color, this.icon = PhosphorIconsBold.check});

  @override
  State<CheckMarkWidget> createState() => _CheckMarkWidgetState();
}

class _CheckMarkWidgetState extends State<CheckMarkWidget> {
  @override
  void initState() {
    super.initState();
    // A custom colour means this is not the success variant.
    final haptics = context.read<AppHaptics>();
    widget.color == null ? haptics.success() : haptics.error();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colors.accent;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion.celebrate,
      curve: context.motion.emphasised,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
      ),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.07)),
        child: Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.14)),
            child: Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: Icon(widget.icon, color: Colors.white, size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
