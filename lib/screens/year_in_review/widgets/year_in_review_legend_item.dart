import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const YearInReviewLegendItem({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        Text(label, style: AppTextStyles.yearInReviewCaption.copyWith(color: context.colors.yearInReviewTextMuted)),
      ],
    );
  }
}
