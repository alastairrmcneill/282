import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

/// Key for [YearInReviewProgressBar].
class YearInReviewProgressLegend extends StatelessWidget {
  final int year;
  const YearInReviewProgressLegend({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        YearInReviewLegendItem(color: context.colors.yearInReviewAccentMuted, label: 'Before $year'),
        YearInReviewLegendItem(color: context.colors.yearInReviewAccent, label: 'New this year'),
      ],
    );
  }
}
