import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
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
    final colors = context.colors;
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
              child: Text(
                '$rank',
                style: AppTextStyles.yearInReviewBodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.yearInReviewTextMuted,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(area.name, overflow: TextOverflow.ellipsis, style: AppTextStyles.yearInReviewTitle),
                  Text(
                    hasNew
                        ? '+${area.newMunrosThisYear} new'
                        : '${area.munrosClimbedThisYear} repeat climb${area.munrosClimbedThisYear > 1 ? 's' : ''}',
                    style: AppTextStyles.yearInReviewCaption.copyWith(
                      color: hasNew ? colors.yearInReviewAccent : colors.yearInReviewTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (area.completedThisYear)
              YearInReviewPill(
                label: 'Complete',
                icon: PhosphorIconsBold.check,
                backgroundColor: colors.yearInReviewAccent,
                foregroundColor: colors.yearInReviewDeep,
              ),
            Text.rich(
              TextSpan(
                text: '${area.munrosClimbedTotal}',
                children: [
                  TextSpan(
                    text: '/${area.areaTotal}',
                    style: TextStyle(fontWeight: FontWeight.w400, color: colors.yearInReviewTextMuted),
                  ),
                ],
              ),
              style: AppTextStyles.yearInReviewBodySmall.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: YearInReviewProgressBar(
            height: 6,
            before: area.munrosClimbedBefore / area.areaTotal,
            added: area.newMunrosThisYear / area.areaTotal,
          ),
        ),
      ],
    );
  }
}
