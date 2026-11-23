import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_highlight_row.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewHighlightsSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewHighlightsSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final biggestDay = review.biggestDay;
    final first = review.firstSummit;
    final latest = review.latestSummit;
    final milestones = review.milestonesReached;

    return YearInReviewSlideLayout(
      eyebrow: 'Highlights',
      title: 'Days to remember',
      child: Column(
        children: [
          if (first != null)
            YearInReviewHighlightRow(
              icon: PhosphorIconsBold.flagBanner,
              label: 'First summit of ${review.year}',
              title: first.munro.name,
              subtitle: YearInReviewFormatters.shortDate(first.date),
            ),
          if (biggestDay != null && biggestDay.munros.length > 1)
            YearInReviewHighlightRow(
              icon: PhosphorIconsBold.lightning,
              label: 'Biggest day · ${YearInReviewFormatters.shortDate(biggestDay.date)}',
              title: '${biggestDay.munros.length} munros in one day',
              subtitle: biggestDay.munros.map((m) => m.name).join(', '),
            ),
          if (milestones.isNotEmpty)
            YearInReviewHighlightRow(
              icon: PhosphorIconsBold.medal,
              label: 'Milestone reached',
              title: milestones.last == 282 ? 'All 282 munros!' : '${milestones.last} munros bagged',
              subtitle: milestones.length > 1 ? 'You passed ${milestones.join(', ')} this year' : null,
            ),
          if (latest != null && latest != first)
            YearInReviewHighlightRow(
              icon: PhosphorIconsBold.flagCheckered,
              label: 'Latest summit',
              title: latest.munro.name,
              subtitle: YearInReviewFormatters.shortDate(latest.date),
            ),
        ],
      ),
    );
  }
}
