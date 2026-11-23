import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_big_number.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_tile.dart';

class YearInReviewSummitsSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewSummitsSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final summitWord = YearInReviewFormatters.plural(review.totalSummits, 'summit');

    return YearInReviewSlideLayout(
      eyebrow: 'Your summits',
      title: 'You stood on top of',
      hero: YearInReviewBigNumber(value: review.totalSummits),
      caption: '$summitWord across ${review.daysOnHill} ${YearInReviewFormatters.plural(review.daysOnHill, 'day')} '
          'on the hill.',
      child: YearInReviewStatGrid(
        tiles: [
          YearInReviewStatTile(
            icon: PhosphorIconsBold.sparkle,
            value: '${review.newMunros}',
            label: 'New ${YearInReviewFormatters.plural(review.newMunros, 'munro')}',
          ),
          YearInReviewStatTile(
            icon: PhosphorIconsBold.arrowsClockwise,
            value: '${review.repeatMunros}',
            label: 'Old favourites revisited',
          ),
          YearInReviewStatTile(
            icon: PhosphorIconsBold.flag,
            value: '${review.totalBaggedAtYearEnd}/282',
            label: 'Bagged by year end',
          ),
          YearInReviewStatTile(
            icon: PhosphorIconsBold.calendarCheck,
            value: '${review.activeMonths}/12',
            label: 'Months with a summit',
          ),
        ],
      ),
    );
  }
}
