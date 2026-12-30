import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';
import 'package:two_eight_two/screens/auth/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/theme.dart';

import 'package:two_eight_two/widgets/widgets.dart';

class OnboardingSignInBottomSheet extends StatefulWidget {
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

  /// Asks a guest to sign in. True once there is a real account.
  static Future<bool> ensureSignedIn(BuildContext context) async {
    if (!context.read<AuthState>().isAnonymous) return true;
    var signedIn = false;
    final analytics = context.read<Analytics>();
    analytics.track(AnalyticsEvent.signInSheetShown);
    await show(
      context,
      onSuccess: (sheetContext, _) async {
        signedIn = true;
        Navigator.of(sheetContext).pop();
      },
    );
    analytics.track(
      AnalyticsEvent.signInSheetClosed,
      props: {AnalyticsProp.response: signedIn ? AnalyticsResponse.signedIn : AnalyticsResponse.dismiss},
    );
    return signedIn;
  }

  @override
  State<OnboardingSignInBottomSheet> createState() => _OnboardingSignInBottomSheetState();
}

class _OnboardingSignInBottomSheetState extends State<OnboardingSignInBottomSheet> {
  String? _error;

  void _setError(String? error) {
    if (mounted) setState(() => _error = error);
  }

  Future<void> _onProviderSuccess(BuildContext context, String userId) async {
    _setError(null);
    await widget.onSuccess(context, userId);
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
    if (userId != null && context.mounted) await widget.onSuccess(context, userId!);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthState>().status == AuthStatus.loading;
    final sheet = AppBottomSheet(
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
          onSuccess: _onProviderSuccess,
          onError: _setError,
        ),
        const SizedBox(height: 12),
        GoogleSignInButton(
          onSuccess: _onProviderSuccess,
          onError: _setError,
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
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.standard,
          child: _error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.warning),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
        const SizedBox(height: 16),
        const ConsentText(),
        const SizedBox(height: 24),
      ],
    );
    return Stack(
      children: [
        sheet,
        if (isLoading) const BlockingLoadingOverlay(),
      ],
    );
  }
}
