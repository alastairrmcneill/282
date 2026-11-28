import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_timeline_marker.dart';

class YearInReviewTimelineItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;
  final List<String> chips;
  final bool emphasised;
  final bool isLast;

  const YearInReviewTimelineItem({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.subtitle,
    this.chips = const [],
    this.emphasised = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              YearInReviewTimelineMarker(icon: icon, filled: emphasised),
              if (!isLast) Expanded(child: Container(width: 2, color: context.colors.storyHighlightMuted)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: emphasised ? context.colors.storyDecoration : context.colors.storySurface,
                  borderRadius: BorderRadius.circular(16),
                  border: emphasised ? Border.all(color: context.colors.storyHighlightMuted) : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.labelMedium?.copyWith(
                        color: emphasised ? context.colors.storyHighlight : context.colors.storyTextMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: textTheme.titleLarge?.copyWith(
                        color: context.colors.storyText,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!, style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted)),
                    ],
                    if (chips.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final chip in chips)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: context.colors.storySurface,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                chip,
                                style: textTheme.labelMedium?.copyWith(color: context.colors.storyText),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
