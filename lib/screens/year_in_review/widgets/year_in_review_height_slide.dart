import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_ben_nevis_stack.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_big_number.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_tile.dart';

class YearInReviewHeightSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewHeightSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final metric = context.watch<SettingsState>().metricHeight;

    return YearInReviewSlideLayout(
      eyebrow: 'Height',
      title: 'Your summits added up to',
      hero: YearInReviewBigNumber(
        value: metric ? review.totalMeters : review.totalFeet,
        suffix: metric ? 'm' : 'ft',
      ),
      caption: YearInReviewFormatters.everestComparison(review.totalMeters),
      child: Column(
        children: [
          YearInReviewBenNevisStack(count: (review.totalMeters / YearInReviewFormatters.benNevisMeters).floor()),
          const SizedBox(height: 12),
          YearInReviewStatGrid(
            tiles: [
              if (review.highestMunro != null)
                YearInReviewStatTile(
                  icon: PhosphorIconsBold.arrowLineUp,
                  value: YearInReviewFormatters.height(
                    meters: review.highestMunro!.meters,
                    feet: review.highestMunro!.feet,
                    metric: metric,
                  ),
                  label: 'Highest: ${review.highestMunro!.name}',
                ),
              if (review.timeOnHill > Duration.zero)
                YearInReviewStatTile(
                  icon: PhosphorIconsBold.timer,
                  value: YearInReviewFormatters.duration(review.timeOnHill),
                  label: 'Time logged on the hill',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
