import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/app_colors_extension.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideSummits extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideSummits({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'YOUR SUMMITS',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
          ),
          const SizedBox(height: 8),
          Text('You stood on top of',
              style: AppTextStyles.yearInReviewHeadline.copyWith(color: context.colors.yearInReviewText)),
          const SizedBox(height: 16),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 12,
              children: [
                Text(
                  '${yearInReview.munrosClimbedThisYear}',
                  style: AppTextStyles.yearInReviewIntroYear.copyWith(
                    color: context.colors.yearInReviewAccent,
                  ),
                ),
                Text(
                  'munros',
                  style: AppTextStyles.yearInReviewHeadline.copyWith(
                    color: context.colors.yearInReviewText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('${yearInReview.munrosClimbedThisYear} summits across ${yearInReview.daysInTheHills} days in the hills',
              style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted)),
          const SizedBox(height: 32),
          YearInReviewStatRow(
            children: [
              YearInReviewStatBox(
                icon: PhosphorIconsBold.sparkle,
                stat: '${yearInReview.newMunrosThisYear}',
                label: 'New munros',
              ),
              YearInReviewStatBox(
                icon: PhosphorIconsBold.repeat,
                stat: '${yearInReview.munrosClimbedThisYear - yearInReview.newMunrosThisYear}',
                label: 'Repeated munros',
              ),
            ],
          ),
          const SizedBox(height: 12),
          YearInReviewStatRow(
            children: [
              YearInReviewStatBox(
                icon: PhosphorIconsBold.flag,
                stat: '${yearInReview.uniqueMunrosClimbedTotal}',
                suffix: '/282',
                label: 'Total munros',
              ),
              YearInReviewStatBox(
                icon: PhosphorIconsBold.calendarCheck,
                stat: '${yearInReview.monthlyMunros.where((count) => count > 0).length}',
                suffix: '/12',
                label: 'Months with a summit',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Your 282 journey',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600, color: context.colors.yearInReviewTextMuted)),
              Text('${(yearInReview.munrosClimbedTotal / 282 * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600, color: context.colors.yearInReviewTextMuted))
            ],
          ),
          const SizedBox(height: 8),
          YearInReviewStackedProgressBar(
            segments: [
              YearInReviewProgressSegment(
                value: (yearInReview.munrosClimbedTotal - yearInReview.newMunrosThisYear) / 282,
                color: context.colors.yearInReviewAccentMuted,
              ),
              YearInReviewProgressSegment(
                value: yearInReview.newMunrosThisYear / 282,
                color: context.colors.yearInReviewAccent,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: context.colors.yearInReviewAccentMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text('Before ${yearInReview.year}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.yearInReviewTextMuted)),
              const SizedBox(width: 12),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: context.colors.yearInReviewAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'New this year',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.yearInReviewTextMuted,
                    ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
