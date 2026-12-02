import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_challenge_ring.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_pill.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewChallengeSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewChallengeSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final target = review.challengeTarget!;
    final remaining = target - review.totalSummits;
    final over = review.totalSummits - target;
    final caption = review.challengeCompleted
        ? 'You set out to climb $target and finished on ${review.totalSummits}.'
        : 'You set a target of $target. $remaining more and you\'d have made it. There\'s always next year.';

    return YearInReviewSlideLayout(
      eyebrow: '${review.year} Challenge',
      title: review.challengeCompleted ? 'Challenge smashed!' : 'So close',
      child: Center(
        child: Column(
          children: [
            const SizedBox(height: 12),
            YearInReviewChallengeRing(completed: review.totalSummits, target: target),
            const SizedBox(height: 36),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: context.colors.storyTextMuted,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
            ),
            if (over > 0) ...[
              const SizedBox(height: 24),
              YearInReviewPill(label: '+$over beyond your target'),
            ],
          ],
        ),
      ),
    );
  }
}
