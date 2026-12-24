import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/app.dart';
import 'package:two_eight_two/screens/age_gate/age_gate_screen.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = context.watch<OnboardingState>();
    final auth = context.watch<AuthState>();
    return const OnboardingScreen();
    // Anonymous accounts are created mid-onboarding, so they must not end it.
    final signedIn = auth.currentUserId != null && !auth.isAnonymous;
    final skipOnboarding = onboarding.hasCompletedOnboarding || signedIn;

    return skipOnboarding
        ? AgeGateScreen(child: HomeScreen(key: homeScreenKey, startingIndex: 0))
        : const OnboardingScreen();
  }
}
