import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideAreas extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideAreas({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final areaCount = yearInReview.areas.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'WHERE YOU WENT',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
          ),
          const SizedBox(height: 8),
          Text(
            'Your top areas',
            style: AppTextStyles.yearInReviewHeadline.copyWith(color: context.colors.yearInReviewText),
          ),
          const SizedBox(height: 16),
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
                  '$areaCount',
                  style: AppTextStyles.yearInReviewYear.copyWith(color: context.colors.yearInReviewAccent),
                ),
                Text(
                  areaCount == 1 ? 'area' : 'areas',
                  style: AppTextStyles.yearInReviewHeadline.copyWith(
                    fontSize: 22,
                    color: context.colors.yearInReviewText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'You climbed in $areaCount ${areaCount == 1 ? 'area' : 'areas'} this year.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
          const SizedBox(height: 26),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: yearInReview.areas
                .asMap()
                .entries
                .map((entry) => YearInReviewAreaRow(rank: entry.key + 1, area: entry.value))
                .toList(),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 16,
            children: [
              YearInReviewLegendItem(
                color: context.colors.yearInReviewAccentMuted,
                label: 'Before ${yearInReview.year}',
              ),
              YearInReviewLegendItem(
                color: context.colors.yearInReviewAccent,
                label: 'New this year',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
