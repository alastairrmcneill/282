import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewBigNumber extends StatelessWidget {
  final int value;
  final String? suffix;

  const YearInReviewBigNumber({
    super.key,
    required this.value,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displaySmall?.copyWith(color: context.colors.storyText, height: 1);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, animated, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: AnimatedFlipCounter(
          value: animated.round(),
          thousandSeparator: ',',
          suffix: suffix,
          duration: Duration.zero,
          textStyle: style,
        ),
      ),
    );
  }
}
