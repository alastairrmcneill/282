import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/push/push.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/in_app_onboarding/screens/in_app_onboarding_notifications.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/state/onboarding_state.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class OnboardingNotificationsScreenArgs {
  final bool fromInAppOnboarding;

  /// Which munro-question branch led here. Always 'yes' for the first-run
  /// flow (the 'no' branch short-circuits before reaching this screen); for
  /// in-app onboarding both branches reach here, so callers must pass it.
  final String branch;
  const OnboardingNotificationsScreenArgs({this.fromInAppOnboarding = false, this.branch = 'yes'});
}

class OnboardingNotificationsScreen extends StatefulWidget {
  static const String route = '/onboarding/notifications';
  const OnboardingNotificationsScreen({super.key, this.fromInAppOnboarding = false, this.branch = 'yes'});

  /// True when reached from the in-app onboarding flow rather than the
  /// first-run onboarding flow - skips marking first-run onboarding complete.
  final bool fromInAppOnboarding;

  /// Which munro-question branch led here ('yes' or 'no').
  final String branch;

  @override
  State<OnboardingNotificationsScreen> createState() => _OnboardingNotificationsScreenState();
}

class _OnboardingNotificationsScreenState extends State<OnboardingNotificationsScreen> {
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<Analytics>().track(
        AnalyticsEvent.onboardingScreenViewed,
        props: {
          AnalyticsProp.stepNumber: widget.fromInAppOnboarding ? (widget.branch == 'yes' ? 3 : 2) : 7,
          AnalyticsProp.stepName: 'notifications',
          AnalyticsProp.source:
              widget.fromInAppOnboarding ? AnalyticsSource.inAppOnboarding : AnalyticsSource.firstRunOnboarding,
          AnalyticsProp.branch: widget.branch,
        },
      );
    });
  }

  Future<void> _complete({required bool enableNotifications}) async {
    context.read<Analytics>().track(
      AnalyticsEvent.onboardingNotificationsResponse,
      props: {
        AnalyticsProp.response: enableNotifications ? AnalyticsResponse.enable : AnalyticsResponse.skip,
        AnalyticsProp.source:
            widget.fromInAppOnboarding ? AnalyticsSource.inAppOnboarding : AnalyticsSource.firstRunOnboarding,
        AnalyticsProp.branch: widget.branch,
      },
    );
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final settingsState = context.read<SettingsState>();
      final pushState = context.read<PushNotificationState>();

      if (enableNotifications) {
        await settingsState.setEnablePushNotifications(true);
        final granted = await pushState.enablePush();
        if (!granted) {
          await settingsState.setEnablePushNotifications(false);
        }
      } else {
        await settingsState.setEnablePushNotifications(false);
        await pushState.disablePush();
      }

      final bulkState = context.read<BulkMunroUpdateState>();
      final munroCompletionState = context.read<MunroCompletionState>();
      final appFlagsRepo = context.read<AppFlagsRepository>();
      final userState = context.read<UserState>();
      final munrosLoggedCount = bulkState.addedMunroCompletions.length;

      if (bulkState.addedMunroCompletions.isNotEmpty) {
        final uid = userState.currentUser?.uid;
        if (uid != null) {
          final remapped = bulkState.addedMunroCompletions.map((c) => c.copyWith(userId: uid)).toList();
          await munroCompletionState.addBulkCompletions(munroCompletions: remapped);
          bulkState.setStartingBulkMunroUpdateList = [];
        }
      }

      await appFlagsRepo.setShowBulkMunroDialog(false);

      final uid = userState.currentUser?.uid;
      if (uid != null) {
        await appFlagsRepo.setShowInAppOnboarding(uid, false);
      }

      if (mounted) {
        if (widget.fromInAppOnboarding) {
          context.read<Analytics>().track(
            AnalyticsEvent.onboardingCompleted,
            props: {
              AnalyticsProp.source: AnalyticsSource.inAppOnboarding,
              AnalyticsProp.branch: widget.branch,
              AnalyticsProp.munrosLogged: munrosLoggedCount,
              AnalyticsProp.notificationsEnabled: enableNotifications,
            },
          );
        } else {
          await context.read<OnboardingState>().markOnboardingCompleted(
                branch: 'yes',
                munrosLogged: munrosLoggedCount,
                notificationsEnabled: enableNotifications,
              );
        }
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, HomeScreen.route, (_) => false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = 'Something went wrong. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _isSaving
                            ? null
                            : () {
                                context.read<AppHaptics>().success();
                                context.read<Analytics>().track(
                                  AnalyticsEvent.onboardingBackTapped,
                                  props: {
                                    AnalyticsProp.stepNumber:
                                        widget.fromInAppOnboarding ? (widget.branch == 'yes' ? 3 : 2) : 7,
                                    AnalyticsProp.stepName: 'notifications',
                                    AnalyticsProp.source: widget.fromInAppOnboarding
                                        ? AnalyticsSource.inAppOnboarding
                                        : AnalyticsSource.firstRunOnboarding,
                                    AnalyticsProp.branch: widget.branch,
                                  },
                                );
                                Navigator.pop(context);
                              },
                        icon: Icon(LucideIcons.chevron_left, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
                const Expanded(child: InAppOnboardingNotifications()),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_error!, style: TextStyle(color: Colors.red[700], fontSize: 14)),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(30, 16, 30, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 54,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF10b981),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                          ),
                          onPressed: _isSaving
                              ? null
                              : () {
                                  context.read<AppHaptics>().success();
                                  _complete(enableNotifications: true);
                                },
                          child: const Text(
                            'Enable Notifications',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: _isSaving
                              ? null
                              : () {
                                  context.read<AppHaptics>().success();
                                  _complete(enableNotifications: false);
                                },
                          child: Text(
                            'Skip for now',
                            style: TextStyle(color: Colors.grey[500], fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isSaving) const BlockingLoadingOverlay(),
          ],
        ),
      ),
    );
  }
}
