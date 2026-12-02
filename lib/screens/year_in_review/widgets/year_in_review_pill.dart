import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool filled;

  const YearInReviewPill({
    super.key,
    required this.label,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? context.colors.storyOnHighlight : context.colors.storyHighlight;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? context.colors.storyHighlight : context.colors.storySurface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: foreground, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
