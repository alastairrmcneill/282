import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewCommunityChart extends StatelessWidget {
  final int percentile;
  final int munrosClimbed;
  const YearInReviewCommunityChart({super.key, required this.percentile, required this.munrosClimbed});

  static const int _barCount = 24;
  static const double _chartHeight = 120;
  static const double _markerLineHeight = 68;
  static const double _markerHalfWidth = 44;
  static const Duration _growDuration = Duration(milliseconds: 1400);
  static const Duration _markerDelay = Duration(milliseconds: 1000);

  // Stylised long-tail shape: decorative, not real distribution data.
  static double _barHeight(int index) => math.max(6.0, 100 * math.exp(-index / 5.5));

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final youIndex = (percentile / 100 * _barCount).floor().clamp(0, _barCount - 1);
    final labelStyle = AppTextStyles.yearInReviewCaption.copyWith(color: colors.yearInReviewTextMuted);

    return Container(
      padding: const EdgeInsets.all(20),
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
                      children: List.generate(
                        _barCount,
                        (i) => Expanded(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: _growDuration,
                            curve: Interval(i * 0.025, 0.4 + i * 0.025, curve: Curves.easeOutCubic),
                            builder: (context, scale, child) => Transform.scale(
                              scaleY: scale,
                              alignment: Alignment.bottomCenter,
                              child: child,
                            ),
                            child: Container(
                              height: _barHeight(i),
                              decoration: BoxDecoration(
                                color: i < youIndex ? colors.yearInReviewAccent : colors.yearInReviewAccentMuted,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: markerX - 1,
                      top: 14,
                      child: YearInReviewEntrance(
                        delay: _markerDelay,
                        offset: const Offset(0, -0.3),
                        child: Container(width: 2, height: _markerLineHeight, color: colors.yearInReviewText),
                      ),
                    ),
                    Positioned(
                      left: pillCenter - _markerHalfWidth,
                      width: _markerHalfWidth * 2,
                      top: -6,
                      child: YearInReviewEntrance(
                        delay: _markerDelay,
                        offset: const Offset(0, -1),
                        child: Center(
                          child: YearInReviewPill(
                            label: 'You · $munrosClimbed',
                            backgroundColor: colors.yearInReviewText,
                            foregroundColor: colors.yearInReviewDeep,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fewer summits', style: labelStyle),
              Text('More summits', style: labelStyle),
            ],
          ),
        ],
      ),
    );
  }
}
