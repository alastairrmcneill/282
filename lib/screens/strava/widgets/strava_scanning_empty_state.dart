import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/strava/widgets/strava_scanning_result_state.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaScanningEmptyState extends StatelessWidget {
  final int activitiesCount;
  final VoidCallback onDone;

  const StravaScanningEmptyState({super.key, required this.activitiesCount, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final activityWord = activitiesCount == 1 ? 'activity' : 'activities';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          StravaScanningResultState(
            isError: false,
            title: 'No Munros found yet',
            subtitle:
                'We checked ${activitiesCount.thousandsSeparator()} $activityWord. '
                'New ones will show up as you record them.',
          ),
          const SizedBox(height: 32),
          CtaButton(height: 56, onPressed: onDone, child: const Text('Back to my map')),
          const SizedBox(height: 24),
          const PoweredByStravaLogo(),
        ],
      ),
    );
  }
}
