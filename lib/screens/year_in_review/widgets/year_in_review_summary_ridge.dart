import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewSummaryRidge extends StatelessWidget {
  const YearInReviewSummaryRidge({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _RidgePainter.artboardWidth / _RidgePainter.artboardHeight,
      child: CustomPaint(
        painter: _RidgePainter(color: context.colors.yearInReviewAccent.withValues(alpha: 0.08)),
      ),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final Color color;
  const _RidgePainter({required this.color});

  static const double artboardWidth = 342;
  static const double artboardHeight = 140;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / artboardWidth;
    final sy = size.height / artboardHeight;
    final path = Path()
      ..moveTo(0, 120 * sy)
      ..lineTo(60 * sx, 80 * sy)
      ..lineTo(100 * sx, 100 * sy)
      ..lineTo(170 * sx, 40 * sy)
      ..lineTo(220 * sx, 90 * sy)
      ..lineTo(260 * sx, 65 * sy)
      ..lineTo(342 * sx, 110 * sy)
      ..lineTo(342 * sx, 140 * sy)
      ..lineTo(0, 140 * sy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) => oldDelegate.color != color;
}
