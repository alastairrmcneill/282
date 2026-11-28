import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_timeline_item.dart';

class YearInReviewHighlightsSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewHighlightsSlide({super.key, required this.review});

  static const int maxChips = 3;

  List<String> _biggestDayChips(YearInReviewDay day) {
    final names = day.munros.map((m) => m.name).toList();
    if (names.length <= maxChips + 1) return names;
    return [...names.take(maxChips), '+${names.length - maxChips} more'];
  }

  @override
  Widget build(BuildContext context) {
    final biggestDay = review.biggestDay;
    final first = review.firstSummit;
    final latest = review.latestSummit;
    final milestones = review.milestonesReached;

    final items = <YearInReviewTimelineItem Function(bool isLast)>[
      if (first != null)
        (isLast) => YearInReviewTimelineItem(
              icon: PhosphorIconsBold.flagBanner,
              label: 'First summit of ${review.year}',
              title: first.munro.name,
              subtitle: YearInReviewFormatters.shortDate(first.date),
              isLast: isLast,
            ),
      if (biggestDay != null && biggestDay.munros.length > 1)
        (isLast) => YearInReviewTimelineItem(
              icon: PhosphorIconsBold.lightning,
              label: 'Biggest day · ${YearInReviewFormatters.shortDate(biggestDay.date)}',
              title: '${biggestDay.munros.length} munros in one day',
              chips: _biggestDayChips(biggestDay),
              emphasised: true,
              isLast: isLast,
            ),
      if (milestones.isNotEmpty)
        (isLast) => YearInReviewTimelineItem(
              icon: PhosphorIconsBold.medal,
              label: 'Milestone reached',
              title: milestones.last == 282 ? 'All 282 munros!' : '${milestones.last} munros bagged',
              subtitle: 'You passed ${milestones.join(', ')} this year',
              isLast: isLast,
            ),
      if (latest != null && latest != first)
        (isLast) => YearInReviewTimelineItem(
              icon: PhosphorIconsBold.flagCheckered,
              label: 'Latest summit',
              title: latest.munro.name,
              subtitle: YearInReviewFormatters.shortDate(latest.date),
              isLast: isLast,
            ),
    ];

    return YearInReviewSlideLayout(
      eyebrow: 'Highlights',
      title: 'Days to remember',
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) items[i](i == items.length - 1),
        ],
      ),
    );
  }
}
