import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';
import 'package:two_eight_two/screens/auth/widgets/widgets.dart';

import 'package:two_eight_two/widgets/widgets.dart';

class OnboardingSignInBottomSheet extends StatelessWidget {
  final Future<void> Function(BuildContext, String) onSuccess;
  const OnboardingSignInBottomSheet({super.key, required this.onSuccess});

  static Future<void> show(
    BuildContext context, {
    required Future<void> Function(BuildContext, String) onSuccess,
  }) async {
    await showAppBottomSheet(
      context: context,
      builder: (context) => OnboardingSignInBottomSheet(onSuccess: onSuccess),
    );
  }

  Future<void> _continueWithEmail(BuildContext context, {required bool logIn}) async {
    String? userId;
    Future<void> closeScreen(BuildContext screenContext, String id) async {
      userId = id;
      Navigator.of(screenContext).pop();
    }

    await Navigator.pushNamed(
      context,
      logIn ? LoginScreen.route : SignUpScreen.route,
      arguments: logIn ? LoginScreenArgs(onSuccess: closeScreen) : SignUpScreenArgs(onSuccess: closeScreen),
    );

    // Run with the sheet's context, the same as the Apple and Google buttons.
    if (userId != null && context.mounted) await onSuccess(context, userId!);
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
        AppleSignInButton(
          onSuccess: onSuccess,
        ),
        const SizedBox(height: 12),
        GoogleSignInButton(
          onSuccess: onSuccess,
        ),
        const SizedBox(height: 12),
        CtaButton(
          backgroundColor: context.colors.authButtonBackground,
          foregroundColor: context.colors.authButtonText,
          borderColor: context.colors.authButtonBorder,
          onPressed: () => _continueWithEmail(context, logIn: false),
          child: AuthButtonLabel(
            icon: Icon(PhosphorIconsRegular.envelope, size: 22, color: context.colors.authButtonText),
            label: 'Continue with email',
          ),
        ),
        TextButton(
          onPressed: () => _continueWithEmail(context, logIn: true),
          child: const Text('Already have an account? Log in'),
        ),
        const SizedBox(height: 16),
        const ConsentText(),
        const SizedBox(height: 24),
      ],
    );
  }
}
