import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewChallengeRing extends StatelessWidget {
  final int completed;
  final int target;

  const YearInReviewChallengeRing({
    super.key,
    required this.completed,
    required this.target,
  });

  static const double size = 240;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final progress = target == 0 ? 0.0 : (completed / target).clamp(0.0, 1.0);
    final smashed = completed >= target;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 20,
                  strokeCap: StrokeCap.round,
                  backgroundColor: context.colors.storySurface,
                  valueColor: AlwaysStoppedAnimation(context.colors.storyHighlight),
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$completed',
                style: textTheme.displayLarge?.copyWith(color: context.colors.storyText, fontSize: 80, letterSpacing: -3),
              ),
              const SizedBox(height: 6),
              Text(
                'of $target',
                style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          if (smashed)
            Positioned(
              right: 8,
              top: 14,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.storyHighlight,
                  border: Border.all(color: context.colors.storyBackgroundStart, width: 6),
                ),
                child: Icon(PhosphorIconsBold.check, size: 20, color: context.colors.storyOnHighlight),
              ),
            ),
        ],
      ),
    );
  }
}
