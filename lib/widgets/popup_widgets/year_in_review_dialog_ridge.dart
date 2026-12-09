import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewDialogRidge extends StatelessWidget {
  const YearInReviewDialogRidge({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RidgePainter(color: context.colors.yearInReviewHighlight.withValues(alpha: 0.08)),
    );
  }
}

class _RidgePainter extends CustomPainter {
  final Color color;

  const _RidgePainter({required this.color});

  // Ridge points on a 342 x 160 artboard, scaled to the painted size.
  static const List<Offset> _points = [
    Offset(0, 115),
    Offset(51, 75),
    Offset(89, 98),
    Offset(144, 45),
    Offset(188, 90),
    Offset(229, 64),
    Offset(280, 106),
    Offset(342, 80),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 342;
    final scaleY = size.height / 160;

    final path = Path()..moveTo(_points.first.dx * scaleX, _points.first.dy * scaleY);
    for (final point in _points.skip(1)) {
      path.lineTo(point.dx * scaleX, point.dy * scaleY);
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_RidgePainter oldDelegate) => oldDelegate.color != color;
}
