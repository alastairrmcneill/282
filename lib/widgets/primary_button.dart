import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/widgets/pressable_scale.dart';

class PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool? disabled;
  final double scale;
  final bool haptic;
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
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
          ),
          onPressed: disabled == true || onPressed == null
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
