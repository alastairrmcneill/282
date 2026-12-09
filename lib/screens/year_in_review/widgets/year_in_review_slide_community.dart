import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideCommunity extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideCommunity({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final community = yearInReview.community;
    final percentile = community.percentile;
    final mostClimbedMunro = yearInReview.communityMostClimbedMunro;
    final numberFormat = NumberFormat.decimalPattern('en_GB');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'HOW YOU COMPARE',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: colors.yearInReviewAccent),
          ),
          const SizedBox(height: 8),
          if (percentile != null) ...[
            Text(
              "You're in the top",
              style: AppTextStyles.yearInReviewHeadline.copyWith(color: colors.yearInReviewText),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 10,
                children: [
                  Text(
                    '${(100 - percentile).clamp(1, 100)}%',
                    style: AppTextStyles.yearInReviewPercent.copyWith(color: colors.yearInReviewAccent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'You logged more summits than $percentile% of the ${numberFormat.format(community.climberCount)} '
              'people who bagged a munro on 282 in ${yearInReview.year}.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.yearInReviewTextMuted),
            ),
            const SizedBox(height: 28),
            YearInReviewCommunityChart(
              percentile: percentile,
              munrosClimbed: yearInReview.munrosClimbedThisYear,
            ),
          ] else
            Text(
              'Part of the community',
              style: AppTextStyles.yearInReviewHeadline.copyWith(color: colors.yearInReviewText),
            ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              YearInReviewCommunityStatCard(
                icon: PhosphorIconsBold.usersThree,
                value: numberFormat.format(community.totalMunrosClimbed),
                label: 'Community summits in ${yearInReview.year}',
              ),
              if (mostClimbedMunro != null)
                YearInReviewCommunityStatCard(
                  icon: PhosphorIconsBold.mountains,
                  value: mostClimbedMunro.name,
                  label: 'Most climbed munro of the year',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
