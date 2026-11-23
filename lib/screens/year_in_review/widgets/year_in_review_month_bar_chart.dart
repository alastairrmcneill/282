import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';

class YearInReviewMonthBarChart extends StatelessWidget {
  final List<int> monthlyCounts;
  final int? highlightedMonth;
  final double height;

  const YearInReviewMonthBarChart({
    super.key,
    required this.monthlyCounts,
    this.highlightedMonth,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxCount = monthlyCounts.fold<int>(0, (max, c) => c > max ? c : max);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(12, (index) {
          final count = monthlyCounts[index];
          final fraction = maxCount == 0 ? 0.0 : count / maxCount;
          final isHighlighted = highlightedMonth == index + 1;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (count > 0)
                    Text(
                      '$count',
                      style: textTheme.labelSmall?.copyWith(
                        color: isHighlighted ? context.colors.storyText : context.colors.storyTextMuted,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Flexible(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraction),
                      duration: Duration(milliseconds: 500 + index * 40),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => FractionallySizedBox(
                        heightFactor: value == 0 ? 0.02 : value,
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isHighlighted ? context.colors.storyHighlight : context.colors.storySurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    YearInReviewFormatters.monthInitial(index + 1),
                    style: textTheme.labelSmall?.copyWith(color: context.colors.storyTextMuted),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
