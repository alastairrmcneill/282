import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewBenNevisCard extends StatelessWidget {
  final double count;
  const YearInReviewBenNevisCard({
    super.key,
    required this.count,
  });

  static const int _columns = 13;
  static const int _maxRows = 10;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rounded = (count * 10).round() / 10;
    final iconCount = rounded.clamp(0, _columns * _maxRows).toDouble();
    final rows = (iconCount / _columns).ceil();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: context.colors.yearInReviewSurface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(PhosphorIconsBold.stack, size: 20, color: context.colors.yearInReviewAccent),
              Expanded(
                child: Text(
                  'Ben Nevis, stacked',
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.colors.yearInReviewText,
                  ),
                ),
              ),
              Text(
                '${rounded.toStringAsFixed(1)}×',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colors.yearInReviewText,
                ),
              ),
            ],
          ),
          if (rows > 0)
            Column(
              spacing: 4,
              children: List.generate(
                rows,
                (row) => Row(
                  spacing: 2,
                  children: List.generate(
                    _columns,
                    (column) {
                      final fill = (iconCount - (row * _columns + column)).clamp(0, 1).toDouble();
                      return Expanded(
                        child: fill > 0 ? YearInReviewPeakIcon(fill: fill) : const SizedBox(height: 18),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
