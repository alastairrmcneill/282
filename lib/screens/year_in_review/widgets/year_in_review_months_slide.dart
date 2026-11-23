import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_month_bar_chart.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewMonthsSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewMonthsSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final busiestMonth = review.busiestMonth!;
    final count = review.busiestMonthCount;

    return YearInReviewSlideLayout(
      eyebrow: 'Your busiest month',
      title: YearInReviewFormatters.monthName(busiestMonth),
      caption: 'You bagged $count ${YearInReviewFormatters.plural(count, 'summit')} in '
          '${YearInReviewFormatters.monthName(busiestMonth)}, more than any other month.',
      child: YearInReviewMonthBarChart(
        monthlyCounts: review.monthlyCounts,
        highlightedMonth: busiestMonth,
      ),
    );
  }
}
