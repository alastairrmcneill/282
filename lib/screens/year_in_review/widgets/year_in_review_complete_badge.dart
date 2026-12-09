import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewCompleteBadge extends StatelessWidget {
  const YearInReviewCompleteBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.yearInReviewOnHighlight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: context.colors.yearInReviewHighlight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(PhosphorIconsBold.check, size: 12, color: color),
          Text(
            'Complete',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
