import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewSlideHighlights extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideHighlights({super.key, required this.yearInReview});

  static const int _maxChips = 3;
  static const Duration _itemStagger = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM');
    final firstDay = yearInReview.firstDayInTheHills;
    final biggestDay = yearInReview.biggestDayInTheHills;
    final lastDay = yearInReview.lastDayInTheHills;
    final milestone = yearInReview.milestonesReached.firstOrNull;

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
              for (final munro in biggestDay.munrosClimbed.take(_maxChips)) YearInReviewPill(label: munro.name),
              if (biggestDay.munrosClimbed.length > _maxChips)
                YearInReviewPill(label: '+${biggestDay.munrosClimbed.length - _maxChips} more'),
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

    return YearInReviewSlideBody(
      children: [
        const YearInReviewSlideHeader(eyebrow: 'Highlights', title: 'Days to remember', largeTitle: true),
        const SizedBox(height: 32),
        Stack(
          children: [
            // Connector runs between the centres of the first and last nodes.
            if (items.length > 1)
              Positioned(
                left: 21,
                top: 30,
                bottom: 30,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: _itemStagger * items.length,
                  builder: (context, scale, child) => Transform.scale(
                    scaleY: scale,
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                  child: Container(width: 2, color: context.colors.yearInReviewAccentMuted),
                ),
              ),
            Column(
              spacing: 14,
              children: [
                for (final (index, item) in items.indexed)
                  YearInReviewEntrance(
                    delay: _itemStagger * index,
                    offset: const Offset(0.2, 0),
                    child: item,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
