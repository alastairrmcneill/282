import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_progress_legend.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_progress_segments.dart';

class YearInReviewJourneyBar extends StatelessWidget {
  final int year;
  final int baggedAtYearEnd;
  final int newThisYear;

  const YearInReviewJourneyBar({
    super.key,
    required this.year,
    required this.baggedAtYearEnd,
    required this.newThisYear,
  });

  static const int totalMunros = 282;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final before = (baggedAtYearEnd - newThisYear).clamp(0, totalMunros);
    final added = newThisYear.clamp(0, totalMunros - before);
    final percent = (baggedAtYearEnd / totalMunros * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your 282 journey',
                style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              '$percent%',
              style: textTheme.bodyMedium?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 8),
        YearInReviewProgressSegments(before: before, added: added, total: totalMunros),
        const SizedBox(height: 8),
        YearInReviewProgressLegend(year: year),
      ],
    );
  }
}
