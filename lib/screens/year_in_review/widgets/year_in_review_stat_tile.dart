import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewStatTile extends StatelessWidget {
  final IconData? icon;
  final String value;
  final String? valueSuffix;
  final String label;

  const YearInReviewStatTile({
    super.key,
    this.icon,
    required this.value,
    this.valueSuffix,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return YearInReviewSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 22, color: context.colors.storyHighlight),
            const SizedBox(height: 10),
          ],
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: value,
                children: [
                  if (valueSuffix != null)
                    TextSpan(
                      text: valueSuffix,
                      style: textTheme.titleMedium?.copyWith(color: context.colors.storyTextMuted),
                    ),
                ],
              ),
              style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText, height: 1.1),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted)),
        ],
      ),
    );
  }
}
