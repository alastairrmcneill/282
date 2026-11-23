import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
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

    return YearInReviewSlideScrollView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(PhosphorIconsBold.mountains, size: 48, color: context.colors.storyHighlight),
        const SizedBox(height: 24),
        Text('$year', style: textTheme.displaySmall?.copyWith(color: context.colors.storyText)),
        Text('Year in Review', style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText)),
        const SizedBox(height: 16),
        Text(
          '$greeting. Let\'s look back at your $year on the hills.',
          style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted),
        ),
        const SizedBox(height: 40),
        Text('Tap to continue', style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
      ],
    );
  }
}
