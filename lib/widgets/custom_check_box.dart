import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class CustomCheckbox extends StatelessWidget {
  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 18,
    this.targetSize = 48,
    this.activeFillColor,
    this.inactiveFillColor,
    this.activeBorderColor,
    this.inactiveBorderColor,
    this.checkColor = Colors.white,
    this.borderRadius = 4,
    this.borderWidth = 0.8,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double size;
  final double targetSize;
  final Color? activeFillColor;
  final Color? inactiveFillColor;
  final Color? activeBorderColor;
  final Color? inactiveBorderColor;
  final Color checkColor;
  final double borderRadius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final activeColor = activeFillColor ?? context.colors.accent;
    final activeBorder = activeBorderColor ?? context.colors.accent;
    final inactiveFill = inactiveFillColor ?? context.colors.surface;
    final inactiveBorder = inactiveBorderColor ?? context.colors.border;
    return InkResponse(
      onTap: () {
        onChanged(!value);
        context.read<AppHaptics>().light();
      },
      highlightShape: BoxShape.circle,
      highlightColor: Colors.transparent,
      containedInkWell: false, // allow splash outside child
      radius: targetSize / 2, // controls splash extent
      child: SizedBox(
        width: targetSize, // hit target size
        height: targetSize, // hit target size
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: value ? activeBorder : inactiveBorder,
                width: borderWidth,
              ),
              color: value ? activeColor : inactiveFill,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value ? 1 : 0),
              duration: context.motion.base,
              curve: Curves.easeOut,
              builder: (context, progress, _) => CustomPaint(
                painter: _CheckMarkPainter(progress: progress, color: checkColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckMarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckMarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.24, size.height * 0.52)
      ..lineTo(size.width * 0.43, size.height * 0.70)
      ..lineTo(size.width * 0.77, size.height * 0.32);

    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckMarkPainter old) => old.progress != progress || old.color != color;
}
