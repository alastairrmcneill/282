import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/auth/widgets/auth_button_label.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

// Custom button for google sign in with shape and method
class GoogleSignInButton extends StatelessWidget {
  final void Function(String)? onError;
  final String? gateSource;
  const GoogleSignInButton({Key? key, this.onError, this.gateSource}) : super(key: key);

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
        if (authResult.success && authResult.showOnboarding && authResult.userId != null) {
          Navigator.pushNamed(
            context,
            InAppOnboardingScreen.route,
            arguments: InAppOnboardingScreenArgs(userId: authResult.userId!, gateSource: gateSource),
          );
        } else if (authResult.success) {
          // Load munro completions before navigating to home
          await context.read<MunroCompletionState>().loadUserMunroCompletions();
          Navigator.pushNamedAndRemoveUntil(
            context,
            HomeScreen.route,
            (route) => false,
          );
        } else if (!authResult.canceled) {
          onError?.call('Sign in failed. Please try again.');
        }
      },
    );
  }
}
