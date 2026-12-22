import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/widgets/pressable_scale.dart';

class CtaButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final double scale;
  final bool haptic;
  final bool? disabled;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final String? analyticsEvent;
  final Map<String, dynamic>? analyticsProperties;

  const CtaButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.analyticsEvent,
    this.analyticsProperties,
    this.width = double.infinity,
    this.height = 48,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.disabled = false,
    this.scale = 0.98,
    this.haptic = true,
  });

  @override
  Widget build(BuildContext context) {
    final analytics = context.read<Analytics>();
    return PressableScale(
      scale: scale,
      enabled: disabled != true && onPressed != null,
      child: SizedBox(
        width: width,
        height: height,
        child: FilledButton(
          style: FilledButton.styleFrom(
            splashFactory: NoSplash.splashFactory,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            side: borderColor != null ? BorderSide(color: borderColor!, width: 0.3) : null,
          ),
          onPressed: disabled == true
              ? null
              : () {
                  if (haptic) context.read<AppHaptics>().success();
                  onPressed!();
                  if (analyticsEvent != null) {
                    analytics.track(analyticsEvent!, props: analyticsProperties);
                  }
                },
          child: child,
        ),
      ),
    );
  }
}
