import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewProgressSegments extends StatelessWidget {
  final int before;
  final int added;
  final int total;
  final double height;

  const YearInReviewProgressSegments({
    super.key,
    required this.before,
    required this.added,
    required this.total,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final safeTotal = total <= 0 ? 1 : total;
    final beforeCount = before.clamp(0, safeTotal);
    final addedCount = added.clamp(0, safeTotal - beforeCount);
    final remaining = safeTotal - beforeCount - addedCount;

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (beforeCount > 0)
              Expanded(flex: beforeCount, child: ColoredBox(color: context.colors.storyHighlightMuted)),
            if (addedCount > 0) Expanded(flex: addedCount, child: ColoredBox(color: context.colors.storyHighlight)),
            if (remaining > 0) Expanded(flex: remaining, child: ColoredBox(color: context.colors.storySurface)),
          ],
        ),
      ),
    );
  }
}
