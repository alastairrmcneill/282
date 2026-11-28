import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewLikesHero extends StatelessWidget {
  final int likes;

  const YearInReviewLikesHero({super.key, required this.likes});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(shape: BoxShape.circle, color: context.colors.storySurface),
          child: Icon(PhosphorIconsFill.heart, size: 32, color: context.colors.storyHighlight),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}
