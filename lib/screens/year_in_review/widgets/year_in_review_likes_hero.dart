import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewLikesHero extends StatelessWidget {
  final int likes;

  const YearInReviewLikesHero({super.key, required this.likes});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            likes.thousandsSeparator(),
            style: textTheme.displayMedium?.copyWith(color: context.colors.storyHighlight),
          ),
        ),
        Text(
          likes == 1 ? 'like from fellow baggers' : 'likes from fellow baggers',
          style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
