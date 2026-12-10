import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

/// One bar per month. The busiest month is highlighted.
class YearInReviewMonthBars extends StatelessWidget {
  final List<int> monthlyMunros;
  final double maxBarHeight;
  final bool showCounts;
  const YearInReviewMonthBars({
    super.key,
    required this.monthlyMunros,
    required this.maxBarHeight,
    this.showCounts = false,
  });

  static const List<String> _monthInitials = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
  static const double _emptyBarHeight = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final busiest = monthlyMunros.reduce((a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 6,
      children: List.generate(12, (month) {
        final count = monthlyMunros[month];
        final isBusiest = count > 0 && count == busiest;
        final labelColor = isBusiest ? colors.yearInReviewText : colors.yearInReviewTextMuted;

        return Expanded(
          child: Column(
            spacing: 6,
            children: [
              if (showCounts)
                Text(
                  count > 0 ? '$count' : '',
                  style: AppTextStyles.yearInReviewCaption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isBusiest ? colors.yearInReviewAccent : colors.yearInReviewTextMuted,
                  ),
                ),
              Container(
                height: count == 0 ? _emptyBarHeight : count / busiest * maxBarHeight,
                decoration: BoxDecoration(
                  color: count == 0
                      ? colors.yearInReviewSurface
                      : isBusiest
                          ? colors.yearInReviewAccent
                          : colors.yearInReviewAccentMuted,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Text(
                _monthInitials[month],
                style: AppTextStyles.yearInReviewCaption.copyWith(fontWeight: FontWeight.w700, color: labelColor),
              ),
            ],
          ),
        );
      }),
    );
  }
}
