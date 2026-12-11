import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewGoalRing extends StatelessWidget {
  final int done;
  final int target;
  const YearInReviewGoalRing({super.key, required this.done, required this.target});

  static const double _size = 260;
  static const Duration _fillDuration = Duration(milliseconds: 1400);
  static const Duration _badgePopDuration = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    final completed = target > 0 && done >= target;
    final progress = target > 0 ? (done / target).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: _fillDuration,
              curve: Curves.easeOutCubic,
              builder: (context, animatedProgress, _) => CustomPaint(
                painter: _RingPainter(
                  progress: animatedProgress,
                  trackColor: context.colors.yearInReviewSurface,
                  progressColor: context.colors.yearInReviewAccent,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                YearInReviewCountUp(value: done, style: AppTextStyles.yearInReviewDisplay),
                Text(
                  'of $target',
                  style: AppTextStyles.yearInReviewBody.copyWith(
                    fontWeight: FontWeight.w500,
                    color: context.colors.yearInReviewTextMuted,
                  ),
                ),
              ],
            ),
          ),
          if (completed)
            Positioned(
              right: 12,
              top: 18,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: _fillDuration + _badgePopDuration,
                curve: Interval(
                  _fillDuration.inMilliseconds / (_fillDuration + _badgePopDuration).inMilliseconds,
                  1,
                  curve: Curves.elasticOut,
                ),
                builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                child: const YearInReviewCheckBadge(),
              ),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  const _RingPainter({required this.progress, required this.trackColor, required this.progressColor});

  static const double _strokeWidth = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - _strokeWidth) / 2 - 8;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    canvas.drawCircle(center, radius, paint..color = trackColor);

    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint
        ..color = progressColor
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
