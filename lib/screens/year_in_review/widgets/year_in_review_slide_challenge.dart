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
    final climbed = yearInReview.munrosClimbedThisYear;
    final target = yearInReview.annualGoal ?? 0;
    final smashed = climbed >= target;

    return YearInReviewSlideBody(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: YearInReviewSlideHeader(
            eyebrow: '${yearInReview.year} challenge',
            title: smashed ? 'Challenge smashed!' : 'Not quite this year',
            largeTitle: true,
          ),
        ),
        const SizedBox(height: 44),
        YearInReviewGoalRing(done: climbed, target: target),
        const SizedBox(height: 40),
        Text(
          'You set out to climb $target and you managed $climbed.',
          textAlign: TextAlign.center,
          style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
        ),
        const SizedBox(height: 40),
        if (smashed)
          YearInReviewPill(
            label: '+${climbed - target} beyond your target',
            foregroundColor: context.colors.yearInReviewAccent,
          ),
      ],
    );
  }
}
