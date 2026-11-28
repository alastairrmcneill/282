import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewRidge extends StatelessWidget {
  final double height;

  const YearInReviewRidge({super.key, this.height = 180});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _RidgePainter(color: context.colors.storyDecoration)),
      ),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final Color color;

  _RidgePainter({required this.color});

  // Peak points as fractions of width/height, left to right.
  static const List<Offset> _points = [
    Offset(0, 0.72),
    Offset(0.15, 0.47),
    Offset(0.26, 0.61),
    Offset(0.42, 0.28),
    Offset(0.55, 0.56),
    Offset(0.67, 0.40),
    Offset(0.82, 0.66),
    Offset(1, 0.50),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, size.height);
    for (final point in _points) {
      path.lineTo(point.dx * size.width, point.dy * size.height);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) => oldDelegate.color != color;
}
