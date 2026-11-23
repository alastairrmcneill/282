import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewStatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const YearInReviewStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.storySurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: context.colors.storyHighlight),
          const SizedBox(height: 10),
          Text(value, style: textTheme.headlineSmall?.copyWith(color: context.colors.storyText)),
          Text(label, style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
        ],
      ),
    );
  }
}
