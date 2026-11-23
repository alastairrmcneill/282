import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_scroll_view.dart';

class YearInReviewSlideLayout extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? hero;
  final String? caption;
  final Widget? child;

  const YearInReviewSlideLayout({
    super.key,
    required this.eyebrow,
    required this.title,
    this.hero,
    this.caption,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return YearInReviewSlideScrollView(
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: textTheme.labelMedium?.copyWith(color: context.colors.storyHighlight, letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        Text(title, style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText)),
        if (hero != null) ...[
          const SizedBox(height: 24),
          hero!,
        ],
        if (caption != null) ...[
          const SizedBox(height: 12),
          Text(caption!, style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted)),
        ],
        if (child != null) ...[
          const SizedBox(height: 28),
          child!,
        ],
      ],
    );
  }
}
