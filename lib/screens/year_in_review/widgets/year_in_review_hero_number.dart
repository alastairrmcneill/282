import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

/// A big headline number with an optional unit beside it, e.g. "34 munros".
/// Scales down to fit the width.
class YearInReviewHeroNumber extends StatelessWidget {
  final String value;
  final String? unit;
  final TextStyle style;
  const YearInReviewHeroNumber({
    super.key,
    required this.value,
    this.unit,
    this.style = AppTextStyles.yearInReviewHero,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 12,
        children: [
          Text(value, style: style.copyWith(color: context.colors.yearInReviewAccent)),
          if (unit != null) Text(unit!, style: AppTextStyles.yearInReviewHeadline),
        ],
      ),
    );
  }
}
