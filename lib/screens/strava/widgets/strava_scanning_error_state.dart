import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/strava/widgets/strava_scanning_result_state.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaScanningErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const StravaScanningErrorState({super.key, required this.onRetry, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const StravaScanningResultState(
            isError: true,
            title: 'Something went wrong',
            subtitle: "We couldn't finish scanning your Strava activities. Please try again.",
          ),
          const SizedBox(height: 32),
          CtaButton(height: 56, onPressed: onRetry, child: const Text('Try again')),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onExit,
            child: Text('Back to my map', style: TextStyle(color: context.colors.textMuted)),
          ),
        ],
      ),
    );
  }
}
