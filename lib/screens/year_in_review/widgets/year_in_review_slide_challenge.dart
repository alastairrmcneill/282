import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideChallenge extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideChallenge({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${yearInReview.year} CHALLENGE',
              style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              yearInReview.munrosClimbedThisYear >= (yearInReview.annualGoal ?? 0)
                  ? "Challenge smashed!"
                  : "Not quite this year",
              style: AppTextStyles.yearInReviewHeadlineLarge.copyWith(color: context.colors.yearInReviewText),
            ),
          ),
          const SizedBox(height: 44),
          YearInReviewGoalRing(
            done: yearInReview.munrosClimbedThisYear,
            target: yearInReview.annualGoal ?? 0,
          ),
          const SizedBox(height: 40),
          Text(
            textAlign: TextAlign.center,
            'You set out to climb ${yearInReview.annualGoal ?? 0} and you managed ${yearInReview.munrosClimbedThisYear}.',
            style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
          const SizedBox(height: 40),
          if (yearInReview.munrosClimbedThisYear >= (yearInReview.annualGoal ?? 0))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: context.colors.yearInReviewSurface,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '+${yearInReview.munrosClimbedThisYear - (yearInReview.annualGoal ?? 0)} beyond your target',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: context.colors.yearInReviewAccent,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
