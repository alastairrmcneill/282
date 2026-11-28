import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';
import 'package:two_eight_two/screens/auth/widgets/widgets.dart';

import 'package:two_eight_two/widgets/widgets.dart';

class OnboardingSignInBottomSheet extends StatelessWidget {
  const OnboardingSignInBottomSheet({super.key});

  static Future<void> show(
    BuildContext context,
  ) async {
    await showAppBottomSheet(
      context: context,
      builder: (context) => OnboardingSignInBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      isDismissible: true,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Save your munros",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Create an account to save your munro summits and get the most out of 282!",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 16),
        AppleSignInButton(),
        const SizedBox(height: 12),
        GoogleSignInButton(),
        const SizedBox(height: 12),
        CtaButton(
          backgroundColor: context.colors.authButtonBackground,
          foregroundColor: context.colors.authButtonText,
          borderColor: context.colors.authButtonBorder,
          onPressed: () {
            // Go to sign in screen
            Navigator.pushNamed(context, SignUpScreen.route);
          },
          child: AuthButtonLabel(
            icon: Icon(PhosphorIconsRegular.envelope, size: 22, color: context.colors.authButtonText),
            label: 'Continue with email',
          ),
        ),
        const SizedBox(height: 16),
        ConsentText(),
        const SizedBox(height: 24),
      ],
    );
  }
}
