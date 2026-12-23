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

    print("🎯 ~ RootGate ~ auth: ${auth.currentUserId}");

    final skipOnboarding = onboarding.hasCompletedOnboarding || auth.currentUserId != null;
    // return const OnboardingScreen();
    return skipOnboarding
        ? AgeGateScreen(child: HomeScreen(key: homeScreenKey, startingIndex: 0))
        : const OnboardingScreen();
  }
}
