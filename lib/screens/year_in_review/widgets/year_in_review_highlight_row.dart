import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewHighlightRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;

  const YearInReviewHighlightRow({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.storySurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: context.colors.storyHighlight),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
                  Text(title, style: textTheme.titleLarge?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w700, height: 1.3)),
                  if (subtitle != null)
                    Text(subtitle!, style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
