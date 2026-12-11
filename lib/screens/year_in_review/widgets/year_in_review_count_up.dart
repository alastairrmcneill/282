import 'package:material_ui/material_ui.dart';

/// Counts a number up from zero to [value], formatting each frame with [format].
class YearInReviewCountUp extends StatelessWidget {
  final int value;
  final String Function(int value)? format;
  final TextStyle? style;
  final Duration delay;
  const YearInReviewCountUp({
    super.key,
    required this.value,
    this.format,
    this.style,
    this.delay = const Duration(milliseconds: 200),
  });

  static const Duration _duration = Duration(milliseconds: 900);

  String _format(int value) => format?.call(value) ?? '$value';

  @override
  Widget build(BuildContext context) {
    final total = delay + _duration;
    final digitStyle = (style ?? const TextStyle()).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    // The invisible final value fixes the size up front so surrounding layout doesn't shift while counting
    return Stack(
      children: [
        Opacity(opacity: 0, child: Text(_format(value), style: digitStyle)),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.toDouble()),
          duration: total,
          curve: Interval(delay.inMilliseconds / total.inMilliseconds, 1, curve: Curves.easeOutCubic),
          builder: (context, current, _) => Text(_format(current.round()), style: digitStyle),
        ),
      ],
    );
  }
}
