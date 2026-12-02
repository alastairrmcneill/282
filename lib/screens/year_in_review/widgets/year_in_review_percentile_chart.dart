import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewPercentileChart extends StatelessWidget {
  final int percentile;
  final int userSummits;

  const YearInReviewPercentileChart({
    super.key,
    required this.percentile,
    required this.userSummits,
  });

  static const int barCount = 24;
  static const double chartHeight = 120;

  // Illustrative long-tail shape: most baggers log a few summits, few log many.
  double _barFraction(int index) => math.max(0.06, math.exp(-index / 5.5));

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final position = (percentile.clamp(0, 100) / 100);
    final youIndex = (position * barCount).floor().clamp(0, barCount - 1);

    return Semantics(
      label: 'You logged more summits than $percentile% of baggers',
      child: YearInReviewSurfaceCard(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        child: Column(
          children: [
            SizedBox(
              height: chartHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final markerX = constraints.maxWidth * position;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(barCount, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1.5),
                              child: Container(
                                height: (chartHeight - 20) * _barFraction(index),
                                decoration: BoxDecoration(
                                  color: index >= youIndex
                                      ? context.colors.storyHighlight
                                      : context.colors.storyHighlightMuted,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                    bottom: Radius.circular(1),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      Positioned(
                        left: (markerX - 40).clamp(0.0, constraints.maxWidth - 80),
                        top: -6,
                        width: 80,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: context.colors.storyText,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'You · $userSummits',
                                style: textTheme.labelMedium?.copyWith(
                                  color: context.colors.storyOnHighlight,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(width: 2, height: 68, color: context.colors.storyText),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Fewer summits', style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
                Text('More summits', style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
