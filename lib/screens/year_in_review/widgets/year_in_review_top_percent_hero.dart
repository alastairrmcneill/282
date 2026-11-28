import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewTopPercentHero extends StatelessWidget {
  final int topPercent;

  const YearInReviewTopPercentHero({super.key, required this.topPercent});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text('Top', style: textTheme.headlineLarge?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w700)),
          const SizedBox(width: 10),
          Text('$topPercent%', style: textTheme.displayLarge?.copyWith(color: context.colors.storyHighlight)),
        ],
      ),
    );
  }
}
