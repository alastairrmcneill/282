import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideSummits extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideSummits({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    const total = YearInReviewCalculator.totalMunros;
    final uniqueTotal = yearInReview.uniqueMunrosClimbedTotal;
    final newThisYear = yearInReview.newMunrosThisYear;
    final activeMonths = yearInReview.monthlyMunros.where((count) => count > 0).length;
    final journeyStyle = AppTextStyles.yearInReviewBody.copyWith(
      fontWeight: FontWeight.w600,
      color: context.colors.yearInReviewTextMuted,
    );

    return YearInReviewSlideBody(
      children: [
        const YearInReviewSlideHeader(eyebrow: 'Your summits', title: 'You stood on top of'),
        const SizedBox(height: 16),
        YearInReviewHeroNumber.count(count: yearInReview.munrosClimbedThisYear, unit: 'munros'),
        const SizedBox(height: 12),
        Text(
          '${yearInReview.munrosClimbedThisYear} summits across ${yearInReview.daysInTheHills} days in the hills',
          style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
        ),
        const SizedBox(height: 32),
        YearInReviewStatRow(
          children: [
            YearInReviewStatBox(
              icon: PhosphorIconsBold.sparkle,
              stat: '$newThisYear',
              label: 'New munros',
            ),
            YearInReviewStatBox(
              icon: PhosphorIconsBold.repeat,
              stat: '${yearInReview.munrosClimbedThisYear - newThisYear}',
              label: 'Repeated munros',
            ),
          ],
        ),
        const SizedBox(height: 12),
        YearInReviewStatRow(
          children: [
            YearInReviewStatBox(
              icon: PhosphorIconsBold.flag,
              stat: '$uniqueTotal',
              suffix: '/$total',
              label: 'Total munros',
            ),
            YearInReviewStatBox(
              icon: PhosphorIconsBold.calendarCheck,
              stat: '$activeMonths',
              suffix: '/12',
              label: 'Months with a summit',
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Your 282 journey', style: journeyStyle),
            Text('${(uniqueTotal / total * 100).round()}%', style: journeyStyle),
          ],
        ),
        const SizedBox(height: 8),
        YearInReviewProgressBar(
          before: (uniqueTotal - newThisYear) / total,
          added: newThisYear / total,
        ),
        const SizedBox(height: 8),
        YearInReviewProgressLegend(year: yearInReview.year),
      ],
    );
  }
}
