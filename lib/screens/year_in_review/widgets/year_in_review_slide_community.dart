import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideCommunity extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideCommunity({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final community = yearInReview.community;
    final percentile = community.percentile;
    final mostClimbedMunro = yearInReview.communityMostClimbedMunro;
    final numberFormat = NumberFormat.decimalPattern('en_GB');

    return YearInReviewSlideBody(
      children: [
        YearInReviewSlideHeader(
          eyebrow: 'How you compare',
          title: percentile == null ? 'Part of the community' : "You're in the top",
        ),
        if (percentile != null) ...[
          const SizedBox(height: 6),
          YearInReviewHeroNumber.count(
            count: (100 - percentile).clamp(1, 100),
            format: (value) => '$value%',
            style: AppTextStyles.yearInReviewDisplay,
          ),
          const SizedBox(height: 14),
          Text(
            'You logged more summits than $percentile% of the ${numberFormat.format(community.climberCount)} '
            'people who bagged a munro on 282 in ${yearInReview.year}.',
            style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
          const SizedBox(height: 28),
          YearInReviewCommunityChart(percentile: percentile, munrosClimbed: yearInReview.munrosClimbedThisYear),
        ],
        const SizedBox(height: 16),
        YearInReviewStatRow(
          children: [
            YearInReviewStatBox(
              stat: numberFormat.format(community.totalMunrosClimbed),
              label: 'Community summits in ${yearInReview.year}',
            ),
            if (mostClimbedMunro != null) YearInReviewStatBox(stat: mostClimbedMunro.name, label: 'Most climbed munro'),
          ],
        ),
      ],
    );
  }
}
