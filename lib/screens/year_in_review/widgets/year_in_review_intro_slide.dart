import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_ridge.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_scroll_view.dart';

class YearInReviewIntroSlide extends StatelessWidget {
  final int year;
  final String? firstName;

  const YearInReviewIntroSlide({
    super.key,
    required this.year,
    this.firstName,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final greeting = (firstName == null || firstName!.isEmpty) ? 'What a year' : 'What a year, $firstName';

    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(left: 0, right: 0, bottom: 0, child: YearInReviewRidge(height: 220)),
        YearInReviewSlideScrollView(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 120),
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: context.colors.storySurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(PhosphorIconsBold.mountains, size: 34, color: context.colors.storyHighlight),
            ),
            const SizedBox(height: 28),
            Text(
              'YEAR IN REVIEW',
              style: textTheme.labelMedium?.copyWith(
                color: context.colors.storyHighlight,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '$year',
                style: textTheme.displayLarge?.copyWith(color: context.colors.storyText, fontSize: 132, letterSpacing: -6),
              ),
            ),
            const SizedBox(height: 20),
            Text(greeting, style: textTheme.headlineLarge?.copyWith(color: context.colors.storyText)),
            const SizedBox(height: 12),
            Text(
              'Every summit, every mile and every early start. Let\'s look back at your $year on the hills.',
              style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted),
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 32,
          child: IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Tap to continue',
                  style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 6),
                Icon(PhosphorIconsBold.caretRight, size: 16, color: context.colors.storyTextMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
