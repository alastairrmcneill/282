import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewCompactStatTile extends StatelessWidget {
  final String value;
  final String label;

  const YearInReviewCompactStatTile({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return YearInReviewSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted),
          ),
        ],
      ),
    );
  }
}
