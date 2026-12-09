import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSummaryStat extends StatelessWidget {
  final String stat;
  final String label;
  const YearInReviewSummaryStat({super.key, required this.stat, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: context.colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              stat,
              maxLines: 1,
              softWrap: false,
              style: AppTextStyles.yearInReviewStat.copyWith(fontSize: 20, color: context.colors.yearInReviewText),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
        ],
      ),
    );
  }
}
