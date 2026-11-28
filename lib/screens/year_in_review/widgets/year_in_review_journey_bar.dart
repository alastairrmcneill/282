import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_legend_item.dart';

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
    final remaining = totalMunros - before - added;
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
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                if (before > 0) Expanded(flex: before, child: ColoredBox(color: context.colors.storyHighlightMuted)),
                if (added > 0) Expanded(flex: added, child: ColoredBox(color: context.colors.storyHighlight)),
                if (remaining > 0) Expanded(flex: remaining, child: ColoredBox(color: context.colors.storySurface)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            YearInReviewLegendItem(color: context.colors.storyHighlightMuted, label: 'Before $year'),
            const SizedBox(width: 16),
            YearInReviewLegendItem(color: context.colors.storyHighlight, label: 'New this year'),
          ],
        ),
      ],
    );
  }
}
