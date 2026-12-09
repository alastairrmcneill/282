import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewAreaRow extends StatelessWidget {
  final int rank;
  final YearInReviewArea area;
  const YearInReviewAreaRow({super.key, required this.rank, required this.area});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasNew = area.newMunrosThisYear > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            SizedBox(
              width: 22,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '$rank',
                  style: AppTextStyles.yearInReviewRank.copyWith(color: context.colors.yearInReviewTextMuted),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    area.name,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      color: context.colors.yearInReviewText,
                    ),
                  ),
                  Text(
                    hasNew ? '+${area.newMunrosThisYear} new' : '${area.munrosClimbedThisYear} repeat climbs',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: hasNew ? context.colors.yearInReviewAccent : context.colors.yearInReviewTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (area.completedThisYear) const YearInReviewCompleteBadge(),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text.rich(
                TextSpan(
                  text: '${area.munrosClimbedTotal}',
                  children: [
                    TextSpan(
                      text: '/${area.areaTotal}',
                      style: TextStyle(fontWeight: FontWeight.w400, color: context.colors.yearInReviewTextMuted),
                    ),
                  ],
                ),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.yearInReviewText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: YearInReviewStackedProgressBar(
            height: 6,
            segments: [
              YearInReviewProgressSegment(
                value: area.munrosClimbedBefore / area.areaTotal,
                color: context.colors.yearInReviewAccentMuted,
              ),
              YearInReviewProgressSegment(
                value: area.newMunrosThisYear / area.areaTotal,
                color: context.colors.yearInReviewAccent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
