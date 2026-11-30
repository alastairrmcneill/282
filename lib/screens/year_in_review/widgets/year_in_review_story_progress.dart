import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewStoryProgress extends StatelessWidget {
  final int count;
  final int currentIndex;
  final Animation<double> progress;

  const YearInReviewStoryProgress({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (index) {
        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(right: index == count - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: context.colors.storySurface,
              borderRadius: BorderRadius.circular(2),
            ),
            child: index == currentIndex
                ? AnimatedBuilder(
                    animation: progress,
                    builder: (context, _) => _Fill(fraction: progress.value),
                  )
                : _Fill(fraction: index < currentIndex ? 1 : 0),
          ),
        );
      }),
    );
  }
}

class _Fill extends StatelessWidget {
  final double fraction;

  const _Fill({required this.fraction});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: fraction.clamp(0.0, 1.0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.storyText,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
