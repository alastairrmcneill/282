import 'package:auto_size_text/auto_size_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewIntroContent extends StatelessWidget {
  final String name;
  final int year;
  const YearInReviewIntroContent({
    super.key,
    required this.name,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YEAR IN REVIEW',
          style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AutoSizeText(
            '$year',
            style: AppTextStyles.yearInReviewIntroYear.copyWith(color: context.colors.yearInReviewText),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'What a year, $name',
          style: AppTextStyles.yearInReviewHeadline.copyWith(color: context.colors.yearInReviewText),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            'How often did you manage to get out and enjoy Scotland\'s great outdoors? Let\'s have a look at what you got up to this year out in the hills!',
            style: textTheme.bodyLarge?.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
        ),
      ],
    );
  }
}
