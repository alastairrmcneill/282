import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideHighlights extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideHighlights({super.key, required this.yearInReview});

  static const int _maxChips = 3;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM');
    final firstDay = yearInReview.firstDayInTheHills;
    final biggestDay = yearInReview.biggestDayInTheHills;
    final lastDay = yearInReview.lastDayInTheHills;
    final milestone = yearInReview.milestonesReached.isEmpty ? null : yearInReview.milestonesReached.first;

    final items = <Widget>[
      YearInReviewTimelineItem(
        icon: PhosphorIconsBold.flag,
        label: 'First summit of ${yearInReview.year}',
        title: firstDay.munrosClimbed.first.name,
        subtitle: dateFormat.format(firstDay.date),
      ),
      if (biggestDay != null && biggestDay.munrosClimbed.length > 1)
        YearInReviewTimelineItem(
          icon: PhosphorIconsBold.lightning,
          highlighted: true,
          label: 'Biggest day · ${dateFormat.format(biggestDay.date)}',
          title: '${biggestDay.munrosClimbed.length} munros in one day',
          footer: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...biggestDay.munrosClimbed.take(_maxChips).map((munro) => YearInReviewMunroChip(label: munro.name)),
              if (biggestDay.munrosClimbed.length > _maxChips)
                YearInReviewMunroChip(label: '+${biggestDay.munrosClimbed.length - _maxChips} more'),
            ],
          ),
        ),
      if (milestone != null)
        YearInReviewTimelineItem(
          icon: PhosphorIconsBold.medal,
          label: 'Milestone reached',
          title: '$milestone munros bagged',
          subtitle: 'You passed $milestone this year',
        ),
      if (lastDay != null && lastDay.date != firstDay.date)
        YearInReviewTimelineItem(
          icon: PhosphorIconsBold.flagCheckered,
          label: 'Latest summit',
          title: lastDay.munrosClimbed.last.name,
          subtitle: dateFormat.format(lastDay.date),
        ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'HIGHLIGHTS',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
          ),
          const SizedBox(height: 8),
          Text(
            'Days to remember',
            style: AppTextStyles.yearInReviewHeadlineLarge.copyWith(color: context.colors.yearInReviewText),
          ),
          const SizedBox(height: 32),
          Stack(
            children: [
              // Connector runs between the centres of the first and last nodes.
              if (items.length > 1)
                Positioned(
                  left: 21,
                  top: 30,
                  bottom: 30,
                  child: Container(width: 2, color: context.colors.yearInReviewAccent.withValues(alpha: 0.3)),
                ),
              Column(spacing: 14, children: items),
            ],
          ),
        ],
      ),
    );
  }
}
