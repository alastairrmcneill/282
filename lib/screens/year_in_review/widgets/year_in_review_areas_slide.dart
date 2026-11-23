import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_area_row.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewAreasSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewAreasSlide({super.key, required this.review});

  static const int maxAreas = 5;

  @override
  Widget build(BuildContext context) {
    final areaCount = review.areas.length;
    final topAreas = review.areas.take(maxAreas).toList();
    final completed = review.areasCompleted;

    return YearInReviewSlideLayout(
      eyebrow: 'Where you went',
      title: 'Your top areas',
      caption: 'You climbed in $areaCount ${YearInReviewFormatters.plural(areaCount, 'area')} this year.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < topAreas.length; i++) YearInReviewAreaRow(rank: i + 1, area: topAreas[i]),
          if (completed.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Area complete: ${completed.join(', ')}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.storyHighlight),
            ),
          ],
        ],
      ),
    );
  }
}
