import 'package:flutter/widgets.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewStackedProgressBar extends StatelessWidget {
  final List<YearInReviewProgressSegment> segments;
  final double height;
  const YearInReviewStackedProgressBar({
    super.key,
    required this.segments,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: context.colors.yearInReviewSurface,
        child: LayoutBuilder(
          builder: (context, constraints) {
            double remaining = 1;
            return Row(
              children: segments.map((segment) {
                // Cap the running total so segments can't overflow the bar.
                final value = segment.value.clamp(0.0, remaining);
                remaining -= value;
                return Container(
                  width: constraints.maxWidth * value,
                  color: segment.color,
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
