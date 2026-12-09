import 'package:flutter/widgets.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewHeightRidge extends StatelessWidget {
  const YearInReviewHeightRidge({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _RidgePainter.artboardWidth / _RidgePainter.artboardHeight,
      child: CustomPaint(
        painter: _RidgePainter(color: context.colors.yearInReviewAccent.withValues(alpha: 0.07)),
      ),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final Color color;

  const _RidgePainter({required this.color});

  static const double artboardWidth = 390;
  static const double artboardHeight = 150;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / artboardWidth, size.height / artboardHeight);

    final path = Path()
      ..addPolygon(const [
        Offset(0, 110),
        Offset(70, 70),
        Offset(120, 92),
        Offset(190, 30),
        Offset(250, 85),
        Offset(300, 60),
        Offset(390, 100),
        Offset(artboardWidth, artboardHeight),
        Offset(0, artboardHeight),
      ], true);
    canvas.drawPath(path, Paint()..color = color);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) => oldDelegate.color != color;
}
