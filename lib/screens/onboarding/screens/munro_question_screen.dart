import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/widgets/widgets.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class MunroQuestionScreen extends StatefulWidget {
  final String source;

  const MunroQuestionScreen({super.key, required this.source});

  @override
  State<MunroQuestionScreen> createState() => _MunroQuestionScreenState();
}

class _MunroQuestionScreenState extends State<MunroQuestionScreen> with SingleTickerProviderStateMixin {
  int get _stepNumber => _isInApp ? 1 : 2;

  void _trackAnswer(String response) {
    final analytics = context.read<Analytics>();
    analytics.registerSuperProperty(AnalyticsProp.onboardingPath, response);
    analytics.setProfileProperties({AnalyticsProp.onboardingPath: response});
    analytics.track(
      AnalyticsEvent.munroQuestionAnswered,
      props: {
        AnalyticsProp.response: response,
        AnalyticsProp.source: widget.source,
        AnalyticsProp.stepNumber: _stepNumber,
        AnalyticsProp.stepName: 'munro_question',
      },
    );
  }

  bool get _isInApp => widget.source == AnalyticsSource.inAppOnboarding;

  void _chooseMunros() {
    _trackAnswer(AnalyticsBranch.manual);
    Navigator.of(context).pushNamed(
      OnboardingBulkLogScreen.route,
      arguments: OnboardingBulkLogScreenArgs(alreadyAuthenticated: _isInApp),
    );
  }

  Future<void> _startFromZero() async {
    _trackAnswer(AnalyticsBranch.fromZero);

    if (_isInApp) {
      Navigator.of(context).pushNamed(
        OnboardingNotificationsScreen.route,
        arguments: const OnboardingNotificationsScreenArgs(fromInAppOnboarding: true, branch: AnalyticsBranch.fromZero),
      );
      return;
    }

    final onboardingState = context.read<OnboardingState>();
    await context.read<AuthState>().discardGuest();
    // RootGate rebuilds once onboarding is marked complete
    await onboardingState.markOnboardingCompleted(branch: AnalyticsBranch.fromZero);
  }

  Widget _buildStravaResponses() {
    return Column(
      children: [
        StaggeredEntrance(
          index: 2,
          child: Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: context.colors.stravaOrange,
                width: 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: context.colors.stravaBackground,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsFill.lightning,
                              size: 12,
                              color: context.colors.stravaOrange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'FASTEST',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(color: context.colors.stravaOrange),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Find them from Strava',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We read your activity history, work out which summits you crossed, and show you the list to confirm.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    ConnectWithStravaButton(
                      source: widget.source,
                      onPressed: () async {
                        _trackAnswer(AnalyticsBranch.strava);

                        final connectionStatus = await context.read<OnboardingState>().connectWithStrava();

                        if (connectionStatus == StravaConnectionStatus.connected) {
                          if (context.mounted) {
                            context.read<Analytics>().track(
                              AnalyticsEvent.onboardingScreenViewed,
                              props: {
                                AnalyticsProp.stepNumber: _isInApp ? 2 : 3,
                                AnalyticsProp.stepName: 'strava_connected',
                                AnalyticsProp.source: widget.source,
                                AnalyticsProp.branch: AnalyticsBranch.strava,
                              },
                            );
                            Navigator.of(context).pushReplacementNamed(
                              OnboardingStravaConnectedScreen.route,
                            );
                          }
                        }
                        return connectionStatus;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        StaggeredEntrance(
          index: 4,
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pick them on a map',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your summits manually on the map or list.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  CtaButton(
                    height: 52,
                    backgroundColor: context.colors.background,
                    borderColor: context.colors.middleGrey.withValues(alpha: 0.5),
                    onPressed: _chooseMunros,
                    child: Text(
                      'Choose manually',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: context.colors.textSubtitle),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.center,
          child: TextButton(
            onPressed: () {
              context.read<AppHaptics>().selection();
              _startFromZero();
            },
            child: Text(
              "I'm starting from zero",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.light.textMuted,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStandardResponses() {
    return Column(
      children: [
        StaggeredEntrance(
          index: 2,
          child: PickOnMapCard(onPressed: _chooseMunros),
        ),
        const SizedBox(height: 16),
        StaggeredEntrance(
          index: 4,
          child: StartFromZeroCard(onPressed: _startFromZero),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool stravaConnectEnabled = context.read<RemoteConfigState>().config.stravaConnectEnabled;

    return SafeArea(
      top: false,
      child: Stack(
        children: [
          Stack(
            children: [
              // Background photo
              Image.network(
                'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=1080',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: const Color(0xFF0f4c35)),
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) => wasSynchronouslyLoaded
                    ? child
                    : AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: context.motion.slow, child: child),
                height: 400,
              ),
              // Gradient to background
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        context.colors.background.withValues(alpha: 0.1),
                        context.colors.background,
                      ],
                      stops: [0.0, 0.4, 1.0],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "How many have\nyou already done?",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: context.colors.textPrimary,
                        height: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Log all your previous Munro summits in one go!',
                    style: TextStyle(
                      fontSize: 16,
                      color: context.colors.textSubtitle,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                stravaConnectEnabled ? _buildStravaResponses() : _buildStandardResponses(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
