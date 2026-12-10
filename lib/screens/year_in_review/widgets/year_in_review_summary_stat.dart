import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewSummaryStat extends StatelessWidget {
  final String value;
  final String label;
  const YearInReviewSummaryStat({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: context.colors.yearInReviewText,
              ),
            ),
          ),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
        ],
      ),
    );
  }
}
