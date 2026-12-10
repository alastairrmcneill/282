import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewSummaryMonthBars extends StatelessWidget {
  final List<int> monthlyMunros;
  const YearInReviewSummaryMonthBars({super.key, required this.monthlyMunros});

  static const double _maxBarHeight = 56;
  static const double _emptyBarHeight = 3;
  static const List<String> _monthInitials = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxCount = monthlyMunros.fold(0, (max, count) => count > max ? count : max);

    return Column(
      spacing: 6,
      children: [
        SizedBox(
          height: _maxBarHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: monthlyMunros.map((count) {
              return Expanded(
                child: Container(
                  height: count > 0 ? count / maxCount * _maxBarHeight : _emptyBarHeight,
                  decoration: BoxDecoration(
                    color: count == 0
                        ? colors.yearInReviewText.withValues(alpha: 0.16)
                        : count == maxCount
                            ? colors.yearInReviewAccent
                            : colors.yearInReviewAccentMuted,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Row(
          spacing: 4,
          children: _monthInitials
              .map(
                (initial) => Expanded(
                  child: Text(
                    initial,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: colors.yearInReviewTextMuted,
                        ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
