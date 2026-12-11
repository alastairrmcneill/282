import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideHeader extends StatelessWidget {
  final String eyebrow;
  final String? title;
  final bool largeTitle;
  const YearInReviewSlideHeader({
    super.key,
    required this.eyebrow,
    this.title,
    this.largeTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
        ),
        if (title != null)
          Text(
            title!,
            style: largeTitle ? AppTextStyles.yearInReviewHeadlineLarge : AppTextStyles.yearInReviewHeadline,
          ),
      ],
    );
  }
}
