import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

/// A big headline number with an optional unit beside it, e.g. "34 munros".
/// Scales down to fit the width. Use [YearInReviewHeroNumber.count] to count the number up.
class YearInReviewHeroNumber extends StatelessWidget {
  final String value;
  final int? count;
  final String Function(int value)? format;
  final String? unit;
  final TextStyle style;
  const YearInReviewHeroNumber({
    super.key,
    required this.value,
    this.unit,
    this.style = AppTextStyles.yearInReviewHero,
  })  : count = null,
        format = null;

  const YearInReviewHeroNumber.count({
    super.key,
    required int this.count,
    this.format,
    this.unit,
    this.style = AppTextStyles.yearInReviewHero,
  }) : value = '';

  @override
  Widget build(BuildContext context) {
    final valueStyle = style.copyWith(color: context.colors.yearInReviewAccent);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 12,
        children: [
          if (count != null)
            YearInReviewCountUp(value: count!, format: format, style: valueStyle)
          else
            Text(value, style: valueStyle),
          if (unit != null) Text(unit!, style: AppTextStyles.yearInReviewHeadline),
        ],
      ),
    );
  }
}
