import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewChallengeSlide extends StatelessWidget {
  final YearInReview review;

  const YearInReviewChallengeSlide({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final target = review.challengeTarget!;
    final progress = (review.totalSummits / target).clamp(0.0, 1.0);
    final remaining = target - review.totalSummits;

    return YearInReviewSlideLayout(
      eyebrow: '${review.year} Challenge',
      title: review.challengeCompleted ? 'Challenge smashed!' : 'So close',
      caption: review.challengeCompleted
          ? 'You set out to climb $target and finished on ${review.totalSummits}.'
          : 'You set a target of $target. $remaining more and you\'d have had it - there\'s always next year.',
      child: Center(
        child: SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 14,
                    strokeCap: StrokeCap.round,
                    backgroundColor: context.colors.storySurface,
                    valueColor: AlwaysStoppedAnimation(context.colors.storyHighlight),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${review.totalSummits}',
                      style: textTheme.displaySmall?.copyWith(color: context.colors.storyText)),
                  Text('of $target', style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
