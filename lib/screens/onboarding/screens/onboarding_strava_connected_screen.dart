import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/strava/strava_connected_colors.dart';
import 'package:two_eight_two/screens/strava/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class OnboardingStravaConnectedScreen extends StatelessWidget {
  static const String route = '/onboarding/strava_connected';
  const OnboardingStravaConnectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    StravaState stravaState = context.read<StravaState>();
    final source = context.read<AuthState>().isAnonymous
        ? AnalyticsSource.firstRunOnboarding
        : AnalyticsSource.inAppOnboarding;
    void trackScanPrompt(String response) => context.read<Analytics>().track(
      AnalyticsEvent.stravaScanPromptResponse,
      props: {AnalyticsProp.response: response, AnalyticsProp.source: source},
    );
    return StravaCelebrationScaffold(
      glowCenter: const Alignment(0, -0.9),
      glowRadius: 2,
      glowOpacity: 0.4,
      glowStop: 0.5,
      children: [
        const Spacer(),
        CheckMarkWidget(),
        const SizedBox(height: 24),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 2,
          child: Text(
            "Strava is connected!",
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: StravaConnectedColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 3,
          child: Text(
            "All your activities are ready to scan",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: StravaConnectedColors.textSubtitle),
            textAlign: TextAlign.center,
          ),
        ),
        const Spacer(),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 5,
          child: StravaConnectedTimelineStep(
            number: 1,
            eyebrow: 'Today',
            title: "Scan every activity you have logged",
            description:
                'We match your history against all 282 summits and hand you the list to confirm. About 30 seconds.',
            isActive: true,
          ),
        ),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 7,
          child: StravaConnectedTimelineStep(
            number: 2,
            eyebrow: 'Every walk after this',
            title: 'They log themselves',
            description:
                'Record on Strava as usual — new Munros turn up in 282 waiting to be confirmed. Already switched on.',
            showConnector: false,
          ),
        ),
        const Spacer(),
        CtaButton(
          height: 56,
          onPressed: () {
            trackScanPrompt(AnalyticsResponse.scan);
            stravaState.startHistoricalScan();
            Navigator.of(context).pushNamed(
              StravaScanningScreen.route,
              arguments: const StravaScanningScreenArgs(fromOnboarding: true),
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(PhosphorIconsBold.scan, color: StravaConnectedColors.background),
              const SizedBox(width: 8),
              const Text('Scan my activities', style: TextStyle(color: StravaConnectedColors.background)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () async {
            trackScanPrompt(AnalyticsResponse.skip);
            await context.read<OnboardingState>().markOnboardingCompleted(
              branch: AnalyticsBranch.strava,
              source: source,
            );
            // This screen replaced RootGate, so it won't rebuild into home by itself.
            if (!context.mounted) return;
            Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
          },
          child: Text(
            'Scan later',
            style: TextStyle(color: StravaConnectedColors.textMuted.withValues(alpha: 0.6)),
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}
