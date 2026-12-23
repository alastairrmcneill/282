import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/screens/onboarding_notifications_screen.dart';

/// Where first-run onboarding goes once signed in with email.
Future<void> navigateAfterOnboardingSignIn(BuildContext context, String userId) async {
  await context.read<MunroCompletionState>().loadUserMunroCompletions();
  if (!context.mounted) return;
  Navigator.pushNamed(context, OnboardingNotificationsScreen.route);
}
