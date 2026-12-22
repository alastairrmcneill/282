import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        YearInReviewEntrance(
          child: Text(
            'YEAR IN REVIEW',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
          ),
        ),
        const SizedBox(height: 4),
        YearInReviewEntrance(
          delay: const Duration(milliseconds: 150),
          offset: const Offset(0, 0.3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text('$year', style: AppTextStyles.yearInReviewHero),
          ),
        ),
        const SizedBox(height: 20),
        YearInReviewEntrance(
          delay: const Duration(milliseconds: 450),
          child: Text('What a year, $name', style: AppTextStyles.yearInReviewHeadline),
        ),
        const SizedBox(height: 12),
        YearInReviewEntrance(
          delay: const Duration(milliseconds: 600),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              'How often did you manage to get out and enjoy Scotland\'s great outdoors? Let\'s have a look at what you got up to this year out in the hills!',
              style: AppTextStyles.yearInReviewBody.copyWith(color: context.colors.yearInReviewTextMuted),
            ),
          ),
        ),
      ],
    );
  }
}
