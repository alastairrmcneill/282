import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/strava/strava_connected_colors.dart';
import 'package:two_eight_two/screens/strava/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaConnectedScreen extends StatelessWidget {
  static const String route = '/strava_connected';
  const StravaConnectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    StravaState stravaState = context.read<StravaState>();
    void trackScanPrompt(String response) => context.read<Analytics>().track(
      AnalyticsEvent.stravaScanPromptResponse,
      props: {AnalyticsProp.response: response, AnalyticsProp.source: AnalyticsSource.dialog},
    );
    return StravaCelebrationScaffold(
      children: [
        const Spacer(),
        CheckMarkWidget(),
        const SizedBox(height: 24),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 2,
          child: Text(
            "Strava connected",
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: StravaConnectedColors.textPrimary),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 3,
          child: Text(
            "That's it! Nothing else to do! We take care of the rest.",
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: StravaConnectedColors.textSubtitle),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 28),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 5,
          child: StravaConnectedStepTile(number: 1, text: 'You record an activity on Strava, same as always'),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 6,
          child: StravaConnectedStepTile(number: 2, text: 'We check it against all 282 summits'),
        ),
        const SizedBox(height: 12),
        StaggeredEntrance(
          delay: const Duration(milliseconds: 80),
          index: 7,
          child: StravaConnectedStepTile(
            number: 3,
            text: "Next time you open 282, confirm and it's on your map",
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
              arguments: const StravaScanningScreenArgs(fromOnboarding: false),
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(PhosphorIconsBold.scan, color: StravaConnectedColors.background),
              const SizedBox(width: 8),
              const Text('Scan my activity history', style: TextStyle(color: StravaConnectedColors.background)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            trackScanPrompt(AnalyticsResponse.skip);
            Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
          },
          child: const Text('None to add', style: TextStyle(color: StravaConnectedColors.textMuted)),
        ),
      ],
    );
  }
}
