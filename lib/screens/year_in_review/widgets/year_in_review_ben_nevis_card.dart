import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewBenNevisCard extends StatelessWidget {
  final double count;
  const YearInReviewBenNevisCard({
    super.key,
    required this.count,
  });

  static const int _columns = 13;
  static const int _maxRows = 10;
  static const Duration _popDuration = Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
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
                  style: AppTextStyles.yearInReviewBodySmall.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text('${rounded.toStringAsFixed(1)}×', style: AppTextStyles.yearInReviewTitle),
            ],
          ),
          for (var row = 0; row < rows; row++)
            Row(
              spacing: 2,
              children: List.generate(_columns, (column) {
                final index = row * _columns + column;
                final fill = (iconCount - index).clamp(0, 1).toDouble();
                final start = index / iconCount.ceil() * 0.7;
                return Expanded(
                  child: fill > 0
                      ? TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: _popDuration,
                          curve: Interval(start, start + 0.3, curve: Curves.easeOutBack),
                          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                          child: YearInReviewPeakIcon(fill: fill),
                        )
                      : const SizedBox(height: 18),
                );
              }),
            ),
        ],
      ),
    );
  }
}
