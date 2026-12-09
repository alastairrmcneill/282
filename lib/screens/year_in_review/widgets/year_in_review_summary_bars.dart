import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewSummaryBars extends StatelessWidget {
  final List<int> monthlyMunros;
  const YearInReviewSummaryBars({super.key, required this.monthlyMunros});

  static const double _maxBarHeight = 70;
  static const List<String> _months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

  @override
  Widget build(BuildContext context) {
    final maxMunros = monthlyMunros.reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        SizedBox(
          height: _maxBarHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 4,
            children: monthlyMunros.map((count) {
              final color = count == 0
                  ? context.colors.yearInReviewSurface
                  : count == maxMunros
                      ? context.colors.yearInReviewAccent
                      : context.colors.yearInReviewAccentMuted;
              return Expanded(
                child: Container(
                  height: count == 0 ? 3 : count / maxMunros * _maxBarHeight,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          spacing: 4,
          children: _months
              .map(
                (m) => Expanded(
                  child: Text(
                    m,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(fontSize: 11, color: context.colors.yearInReviewTextMuted),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
