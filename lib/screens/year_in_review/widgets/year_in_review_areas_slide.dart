import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_area_row.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_big_number.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_progress_legend.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewAreasSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewAreasSlide({super.key, required this.review});

  static const int maxAreas = 6;

  @override
  Widget build(BuildContext context) {
    final areaCount = review.areas.length;
    final topAreas = review.areas.take(maxAreas).toList();
    final shownAreas = topAreas.map((a) => a.area).toSet();
    final completedElsewhere = review.areasCompleted.where((a) => !shownAreas.contains(a)).toList();
    final areaWord = YearInReviewFormatters.plural(areaCount, 'area');

    return YearInReviewSlideLayout(
      eyebrow: 'Where you went',
      title: 'Your top areas',
      hero: YearInReviewBigNumber(value: areaCount, unit: areaWord),
      caption: 'You climbed in $areaCount $areaWord this year.',
      child: Column(
        children: [
          for (int i = 0; i < topAreas.length; i++) YearInReviewAreaRow(rank: i + 1, area: topAreas[i]),
          const SizedBox(height: 2),
          YearInReviewProgressLegend(year: review.year),
          if (completedElsewhere.isNotEmpty) ...[
            const SizedBox(height: 16),
            YearInReviewSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(PhosphorIconsBold.flagCheckered, size: 24, color: context.colors.storyHighlight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Also completed: ${completedElsewhere.join(', ')}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: context.colors.storyText,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
