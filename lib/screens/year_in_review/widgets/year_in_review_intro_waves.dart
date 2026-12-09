import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewIntroWaves extends StatelessWidget {
  const YearInReviewIntroWaves({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavesPainter(color: AppColors.dark.yearInReviewHighlight.withValues(alpha: 0.09)),
    );
  }
}

class _WavesPainter extends CustomPainter {
  final Color color;

  const _WavesPainter({required this.color});

  static const double _artboardWidth = 390;

  // Design coords include the status bar + top bar, which sit above the slide.
  static const double _topOffset = 100;

  // [startX, startY, c1x, c1y, c2x, c2y, x, y, c3x, c3y, c4x, c4y, x, y]
  static const List<List<double>> _waves = [
    [-20, 160, 60, 120, 140, 190, 220, 150, 300, 110, 360, 110, 420, 150],
    [-20, 200, 70, 160, 150, 230, 230, 190, 310, 150, 360, 150, 420, 190],
    [-20, 240, 80, 205, 160, 270, 240, 232, 320, 194, 360, 195, 420, 232],
    [-20, 280, 90, 250, 170, 310, 250, 275, 330, 240, 360, 240, 420, 275],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _artboardWidth;

    canvas
      ..save()
      ..scale(scale)
      ..translate(0, -_topOffset);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final w in _waves) {
      final path = Path()
        ..moveTo(w[0], w[1])
        ..cubicTo(w[2], w[3], w[4], w[5], w[6], w[7])
        ..cubicTo(w[8], w[9], w[10], w[11], w[12], w[13]);
      canvas.drawPath(path, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) => oldDelegate.color != color;
}
