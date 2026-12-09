import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewTimelineCard extends StatelessWidget {
  final String label;
  final String title;
  final String? subtitle;
  final Widget? footer;
  final bool highlighted;
  const YearInReviewTimelineCard({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
    this.footer,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: highlighted ? colors.yearInReviewAccent.withValues(alpha: 0.18) : colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(16),
        border: highlighted ? Border.all(color: colors.yearInReviewAccentMuted) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: highlighted ? colors.yearInReviewAccent : colors.yearInReviewTextMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.yearInReviewSubtitle.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.3,
              color: colors.yearInReviewText,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: textTheme.bodyMedium?.copyWith(color: colors.yearInReviewTextMuted),
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 8),
            footer!,
          ],
        ],
      ),
    );
  }
}
