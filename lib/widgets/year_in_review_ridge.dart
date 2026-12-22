import 'package:material_ui/material_ui.dart';

/// A filled mountain-ridge silhouette. [points] trace the ridge line on an
/// [artboardWidth] x [artboardHeight] artboard; the shape is closed along the
/// bottom edge and scaled to fit.
class YearInReviewRidge extends StatelessWidget {
  final List<Offset> points;
  final double artboardWidth;
  final double artboardHeight;
  final Color color;

  const YearInReviewRidge({
    super.key,
    required this.points,
    required this.artboardWidth,
    required this.artboardHeight,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: artboardWidth / artboardHeight,
      child: CustomPaint(
        painter: _RidgePainter(
          points: points,
          artboardWidth: artboardWidth,
          artboardHeight: artboardHeight,
          color: color,
        ),
      ),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final List<Offset> points;
  final double artboardWidth;
  final double artboardHeight;
  final Color color;

  const _RidgePainter({
    required this.points,
    required this.artboardWidth,
    required this.artboardHeight,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / artboardWidth, size.height / artboardHeight);

    final path = Path()
      ..addPolygon([
        ...points,
        Offset(artboardWidth, artboardHeight),
        Offset(0, artboardHeight),
      ], true);
    canvas.drawPath(path, Paint()..color = color);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) => oldDelegate.color != color || oldDelegate.points != points;
}
