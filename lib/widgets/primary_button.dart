import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';

class PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool? disabled;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? analyticsEvent;
  final Map<String, dynamic>? analyticsProperties;

  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.analyticsEvent,
    this.analyticsProperties,
    this.width = double.infinity,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 48,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final analytics = context.read<Analytics>();
    return SizedBox(
      width: width,
      height: height,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
        ),
        onPressed: disabled == true || onPressed == null
            ? null
            : () {
                onPressed!();
                if (analyticsEvent != null) {
                  analytics.track(analyticsEvent!, props: analyticsProperties);
                }
              },
        child: child,
      ),
    );
  }
}
