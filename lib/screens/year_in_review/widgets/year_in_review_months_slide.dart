import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_month_bar_chart.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_tile.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewMonthsSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewMonthsSlide({super.key, required this.review});

  String get _season {
    final first = review.monthlyCounts.indexWhere((c) => c > 0) + 1;
    final last = review.monthlyCounts.lastIndexWhere((c) => c > 0) + 1;
    if (first == last) return YearInReviewFormatters.shortMonthName(first);
    return '${YearInReviewFormatters.shortMonthName(first)} – ${YearInReviewFormatters.shortMonthName(last)}';
  }

  @override
  Widget build(BuildContext context) {
    final busiestMonth = review.busiestMonth!;
    final count = review.busiestMonthCount;
    final monthName = YearInReviewFormatters.monthName(busiestMonth);

    return YearInReviewSlideLayout(
      eyebrow: 'Your busiest month',
      hero: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          monthName,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(color: context.colors.storyHighlight),
        ),
      ),
      caption: 'You bagged $count ${YearInReviewFormatters.plural(count, 'munro')} in $monthName, '
          'more than any other month.',
      child: Column(
        children: [
          YearInReviewSurfaceCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(11, 20, 11, 14),
            child: YearInReviewMonthBarChart(
              monthlyCounts: review.monthlyCounts,
              highlightedMonth: busiestMonth,
              height: 260,
            ),
          ),
          const SizedBox(height: 12),
          YearInReviewStatGrid(
            tiles: [
              YearInReviewStatTile(value: '${review.activeMonths}', label: 'Active months'),
              YearInReviewStatTile(value: _season, label: 'Your season'),
            ],
          ),
        ],
      ),
    );
  }
}
