import 'package:two_eight_two/support/app_haptics.dart';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/screens/auth/helpers/helpers.dart';
import 'package:two_eight_two/screens/auth/auth_error_messages.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class AppleSignInButton extends StatelessWidget {
  final SignInWithAppleButtonStyle? style;
  final Future<void> Function(BuildContext, String) onSuccess;
  final void Function(String)? onError;
  final String? gateSource;
  const AppleSignInButton({super.key, this.style, required this.onSuccess, this.onError, this.gateSource});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (Platform.isIOS) {
      return SignInWithAppleButton(
        text: 'Continue with Apple',
        style: style ?? (isDark ? SignInWithAppleButtonStyle.white : SignInWithAppleButtonStyle.black),
        onPressed: () async {
          context.read<AppHaptics>().success();
          final authResult = await context.read<AuthState>().signInWithApple(
            source: gateSource != null ? AnalyticsSource.inAppOnboarding : null,
            gateSource: gateSource,
          );

          if (!context.mounted) return;

          if (authResult.success && authResult.userId != null) {
            showStravaReleasedMessage(context, authResult);
            await onSuccess(context, authResult.userId!);
          } else if (!authResult.canceled) {
            onError?.call(mapAuthErrorMessage(authResult.errorMessage, provider: 'Apple'));
          }
        },
        height: 48,
        borderRadius: BorderRadius.circular(100),
      );
    } else {
      // If not then return nothing
      return const SizedBox();
    }
  }
}
