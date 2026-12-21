import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class PostImagePlaceholder extends StatelessWidget {
  const PostImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _MountainPlaceholderPainter(
          background: context.colors.placeholderBackground,
          mountain: context.colors.placeholderMountain,
        ),
      ),
    );
  }
}

class _MountainPlaceholderPainter extends CustomPainter {
  final Color background;
  final Color mountain;

  const _MountainPlaceholderPainter({required this.background, required this.mountain});

  static const double _viewBox = 600;

  static const List<List<Offset>> _peaks = [
    [Offset(106, 376), Offset(157, 282), Offset(167, 282), Offset(201, 224), Offset(310, 376)],
    [Offset(106, 376), Offset(246, 258), Offset(294, 298), Offset(318, 286), Offset(496, 376)],
    [Offset(106, 376), Offset(388, 307), Offset(400, 314), Offset(428, 281), Offset(496, 376)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    // Same scaling as BoxFit.cover, centred
    final scale = size.width > size.height ? size.width / _viewBox : size.height / _viewBox;
    canvas.translate((size.width - _viewBox * scale) / 2, (size.height - _viewBox * scale) / 2);
    canvas.scale(scale);

    final paint = Paint()..color = mountain.withValues(alpha: 0.5);
    for (final points in _peaks) {
      canvas.drawPath(Path()..addPolygon(points, true), paint);
    }
  }

  @override
  bool shouldRepaint(_MountainPlaceholderPainter old) => old.background != background || old.mountain != mountain;
}
