import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';

/// Default destination after sign in: in-app onboarding for new users, otherwise home.
Future<void> navigateAfterSignIn(BuildContext context, String userId, {String? gateSource}) async {
  if (context.read<AppFlagsRepository>().showInAppOnboarding(userId)) {
    Navigator.pushNamed(
      context,
      InAppOnboardingScreen.route,
      arguments: InAppOnboardingScreenArgs(userId: userId, gateSource: gateSource),
    );
    return;
  }

  await context.read<MunroCompletionState>().loadUserMunroCompletions();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(context, HomeScreen.route, (route) => false);
}
