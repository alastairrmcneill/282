import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';

class YearInReviewAreaRow extends StatelessWidget {
  final int rank;
  final YearInReviewArea area;

  const YearInReviewAreaRow({
    super.key,
    required this.rank,
    required this.area,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fraction = area.areaTotal == 0 ? 0.0 : area.munroCount / area.areaTotal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text('$rank', style: textTheme.titleMedium?.copyWith(color: context.colors.storyHighlight)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(area.area, style: textTheme.titleMedium?.copyWith(color: context.colors.storyText)),
                    ),
                    Text(
                      '${area.munroCount}/${area.areaTotal}',
                      style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    backgroundColor: context.colors.storySurface,
                    valueColor: AlwaysStoppedAnimation(context.colors.storyHighlight),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
