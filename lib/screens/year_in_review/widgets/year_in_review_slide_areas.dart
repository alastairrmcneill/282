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
    final areaWord = areaCount == 1 ? 'area' : 'areas';

    return YearInReviewSlideBody(
      children: [
        const YearInReviewSlideHeader(eyebrow: 'Where you went', title: 'Your top areas'),
        const SizedBox(height: 16),
        YearInReviewHeroNumber.count(count: areaCount, unit: areaWord, style: AppTextStyles.yearInReviewDisplay),
        const SizedBox(height: 12),
        Text(
          'You climbed in $areaCount $areaWord this year.',
          style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
        ),
        const SizedBox(height: 26),
        for (final (index, area) in yearInReview.areas.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: YearInReviewAreaRow(rank: index + 1, area: area),
          ),
        const SizedBox(height: 2),
        YearInReviewProgressLegend(year: yearInReview.year),
      ],
    );
  }
}
