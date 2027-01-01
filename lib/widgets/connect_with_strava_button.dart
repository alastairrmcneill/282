import 'package:two_eight_two/analytics/analytics.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/pressable_scale.dart';

/// Shows a spinner while connecting and an inline message if it fails.
class ConnectWithStravaButton extends StatefulWidget {
  final Future<StravaConnectionStatus> Function() onPressed;

  /// An [AnalyticsSource] value.
  final String source;

  const ConnectWithStravaButton({
    super.key,
    required this.source,
    required this.onPressed,
  });

  @override
  State<ConnectWithStravaButton> createState() => _ConnectWithStravaButtonState();
}

class _ConnectWithStravaButtonState extends State<ConnectWithStravaButton> {
  bool _isConnecting = false;
  String? _error;

  Future<void> _connect() async {
    final haptics = context.read<AppHaptics>();
    haptics.light();
    setState(() {
      _isConnecting = true;
      _error = null;
    });

    final analytics = context.read<Analytics>();
    final stravaState = context.read<StravaState>();
    final source = widget.source;
    analytics.track(AnalyticsEvent.stravaConnectTapped, props: {AnalyticsProp.source: source});

    final status = await widget.onPressed();
    analytics.track(
      AnalyticsEvent.stravaConnectResult,
      props: {
        AnalyticsProp.source: source,
        AnalyticsProp.status: status.name,
        if (status == StravaConnectionStatus.error) AnalyticsProp.reason: stravaState.connectErrorMessage,
      },
    );
    if (status == StravaConnectionStatus.error) haptics.error();
    if (!mounted) return;
    setState(() {
      _isConnecting = false;
      _error = status == StravaConnectionStatus.error
          ? context.read<StravaState>().connectErrorMessage ?? "Couldn't connect to Strava. Please try again."
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Semantics(
            button: true,
            enabled: !_isConnecting,
            label: _isConnecting ? 'Connecting to Strava' : 'Connect with Strava',
            child: PressableScale(
              enabled: !_isConnecting,
              child: GestureDetector(
                onTap: _isConnecting ? null : _connect,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedOpacity(
                      opacity: _isConnecting ? 0.4 : 1,
                      duration: context.motion.base,
                      child: SvgPicture.asset(
                        'assets/icons/btn_strava_connect_with_orange.svg',
                        height: 48,
                        excludeFromSemantics: true,
                      ),
                    ),
                    if (_isConnecting)
                      SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: context.colors.stravaOrange),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.standard,
          child: _error != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.warning),
                    textAlign: TextAlign.center,
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
