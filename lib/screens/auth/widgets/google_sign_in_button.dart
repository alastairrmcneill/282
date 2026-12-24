import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/screens/auth/helpers/helpers.dart';
import 'package:two_eight_two/screens/auth/auth_error_messages.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/auth/widgets/auth_button_label.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

// Custom button for google sign in with shape and method
class GoogleSignInButton extends StatelessWidget {
  final Future<void> Function(BuildContext, String) onSuccess;
  final void Function(String)? onError;
  final String? gateSource;
  const GoogleSignInButton({super.key, required this.onSuccess, this.onError, this.gateSource});

  @override
  Widget build(BuildContext context) {
    return CtaButton(
      backgroundColor: context.colors.authButtonBackground,
      foregroundColor: context.colors.authButtonText,
      borderColor: context.colors.authButtonBorder,
      child: AuthButtonLabel(
        icon: Image.asset("assets/images/google_icon.png", width: 20, height: 20),
        label: 'Continue with Google',
      ),
      onPressed: () async {
        final authResult = await context.read<AuthState>().signInWithGoogle(
          source: gateSource != null ? AnalyticsSource.inAppOnboarding : null,
          gateSource: gateSource,
        );

        if (!context.mounted) return;

        if (authResult.success && authResult.userId != null) {
          showStravaReleasedMessage(context, authResult);
          await onSuccess(context, authResult.userId!);
        } else if (!authResult.canceled) {
          onError?.call(mapAuthErrorMessage(authResult.errorMessage, provider: 'Google'));
        }
      },
    );
  }
}
