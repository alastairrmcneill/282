import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewCommunityChart extends StatelessWidget {
  final int percentile;
  final int munrosClimbed;
  const YearInReviewCommunityChart({super.key, required this.percentile, required this.munrosClimbed});

  static const int _barCount = 24;
  static const double _chartHeight = 120;
  static const double _markerLineHeight = 68;
  static const double _markerHalfWidth = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final youIndex = (percentile / 100 * _barCount).floor().clamp(0, _barCount - 1);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        color: colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _chartHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final markerX = (youIndex + 0.5) / _barCount * width;
                final pillCenter = markerX.clamp(_markerHalfWidth, width - _markerHalfWidth);

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 3,
                      children: List.generate(_barCount, (i) {
                        // Stylised long-tail shape: decorative, not real distribution data.
                        final height = math.max(6.0, 100 * math.exp(-i / 5.5));
                        return Expanded(
                          child: Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: i >= youIndex
                                  ? colors.yearInReviewAccent.withValues(alpha: 0.32)
                                  : colors.yearInReviewAccent,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3),
                                bottom: Radius.circular(1),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    Positioned(
                      left: markerX - 1,
                      top: 14,
                      child: Container(width: 2, height: _markerLineHeight, color: colors.yearInReviewText),
                    ),
                    Positioned(
                      left: pillCenter - _markerHalfWidth,
                      width: _markerHalfWidth * 2,
                      top: -6,
                      child: Center(child: YearInReviewChartMarker(label: 'You · $munrosClimbed')),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fewer summits', style: _labelStyle(context)),
              Text('More summits', style: _labelStyle(context)),
            ],
          ),
        ],
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.copyWith(color: context.colors.yearInReviewTextMuted);
}
