import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class RowHighlightSplash extends InteractiveInkFeature {
  static const InteractiveInkFeatureFactory splashFactory = _RowHighlightSplashFactory();

  final TextDirection _textDirection;
  final RectCallback? _rectCallback;
  final BorderRadius _borderRadius;
  late final AnimationController _fade;

  RowHighlightSplash({
    required super.controller,
    required super.referenceBox,
    required super.color,
    required TextDirection textDirection,
    super.customBorder,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    super.onRemoved,
  })  : _textDirection = textDirection,
        _rectCallback = rectCallback,
        _borderRadius = borderRadius ?? BorderRadius.zero {
    _fade = AnimationController(
      value: 1,
      duration: AppMotion.normal.base,
      vsync: controller.vsync,
    )
      ..addListener(controller.markNeedsPaint)
      ..addStatusListener((status) {
        if (status.isDismissed) dispose();
      });
    controller.addInkFeature(this);
  }

  @override
  void confirm() => _fade.reverse();

  @override
  void cancel() => _fade.reverse();

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {
    final rect = _rectCallback?.call() ?? Offset.zero & referenceBox.size;
    final paint = Paint()..color = color.withValues(alpha: color.a * _fade.value);
    canvas.save();
    canvas.transform(transform.storage);
    if (customBorder != null) {
      canvas.drawPath(customBorder!.getOuterPath(rect, textDirection: _textDirection), paint);
    } else {
      canvas.drawRRect(_borderRadius.toRRect(rect), paint);
    }
    canvas.restore();
  }
}

class _RowHighlightSplashFactory extends InteractiveInkFeatureFactory {
  const _RowHighlightSplashFactory();

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    // Unbounded ink, such as bottom nav items, shows nothing on iOS.
    if (!containedInkWell) {
      return NoSplash.splashFactory.create(
        controller: controller,
        referenceBox: referenceBox,
        position: position,
        color: color,
        textDirection: textDirection,
        onRemoved: onRemoved,
      );
    }
    return RowHighlightSplash(
      controller: controller,
      referenceBox: referenceBox,
      color: color,
      textDirection: textDirection,
      customBorder: customBorder,
      rectCallback: rectCallback,
      borderRadius: borderRadius,
      onRemoved: onRemoved,
    );
  }
}
