import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_legend_item.dart';

class YearInReviewProgressLegend extends StatelessWidget {
  final int year;

  const YearInReviewProgressLegend({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        YearInReviewLegendItem(color: context.colors.storyHighlightMuted, label: 'Before $year'),
        const SizedBox(width: 16),
        YearInReviewLegendItem(color: context.colors.storyHighlight, label: 'New this year'),
      ],
    );
  }
}
