import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';

class YearInReviewMonthBarChart extends StatelessWidget {
  final List<int> monthlyCounts;
  final int? highlightedMonth;
  final double height;
  final bool showCounts;

  const YearInReviewMonthBarChart({
    super.key,
    required this.monthlyCounts,
    this.highlightedMonth,
    this.height = 160,
    this.showCounts = true,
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
          final barColor = isHighlighted
              ? context.colors.storyHighlight
              : count > 0
                  ? context.colors.storyHighlightMuted
                  : context.colors.storySurface;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showCounts && count > 0) ...[
                    Text(
                      '$count',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isHighlighted ? context.colors.storyHighlight : context.colors.storyTextMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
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
                            color: barColor,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    YearInReviewFormatters.monthInitial(index + 1),
                    style: textTheme.labelMedium?.copyWith(
                      color: isHighlighted ? context.colors.storyText : context.colors.storyTextMuted,
                    ),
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
