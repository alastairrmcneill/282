import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewIntroRidge extends StatelessWidget {
  const YearInReviewIntroRidge({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _RidgePainter.artboardWidth / _RidgePainter.artboardHeight,
      child: CustomPaint(
        painter: _RidgePainter(
          backColor: AppColors.dark.yearInReviewHighlight.withValues(alpha: 0.08),
          frontColor: AppColors.dark.yearInReviewShadow.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final Color backColor;
  final Color frontColor;

  const _RidgePainter({required this.backColor, required this.frontColor});

  static const double artboardWidth = 390;
  static const double artboardHeight = 220;

  static const List<Offset> _backRidge = [
    Offset(0, 150),
    Offset(60, 95),
    Offset(95, 120),
    Offset(150, 55),
    Offset(200, 110),
    Offset(240, 80),
    Offset(300, 135),
    Offset(340, 100),
    Offset(390, 130),
  ];

  static const List<Offset> _frontRidge = [
    Offset(0, 185),
    Offset(45, 150),
    Offset(100, 175),
    Offset(170, 120),
    Offset(230, 165),
    Offset(280, 140),
    Offset(330, 170),
    Offset(390, 150),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / artboardWidth, size.height / artboardHeight);

    canvas.drawPath(_ridgePath(_backRidge), Paint()..color = backColor);
    canvas.drawPath(_ridgePath(_frontRidge), Paint()..color = frontColor);

    canvas.restore();
  }

  Path _ridgePath(List<Offset> points) {
    return Path()
      ..addPolygon([
        ...points,
        const Offset(artboardWidth, artboardHeight),
        const Offset(0, artboardHeight),
      ], true);
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) =>
      oldDelegate.backColor != backColor || oldDelegate.frontColor != frontColor;
}
