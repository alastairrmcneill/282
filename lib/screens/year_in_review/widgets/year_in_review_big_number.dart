import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewBigNumber extends StatelessWidget {
  final int value;
  final String? suffix;
  final String? unit;

  const YearInReviewBigNumber({
    super.key,
    required this.value,
    this.suffix,
    this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.displayLarge?.copyWith(color: context.colors.storyHighlight);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animated, _) => AnimatedFlipCounter(
              value: animated.round(),
              thousandSeparator: ',',
              suffix: suffix,
              duration: Duration.zero,
              textStyle: style,
            ),
          ),
          if (unit != null) ...[
            const SizedBox(width: 12),
            Text(unit!, style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText)),
          ],
        ],
      ),
    );
  }
}
