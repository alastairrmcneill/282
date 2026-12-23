import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaDisconnectTile extends StatelessWidget {
  const StravaDisconnectTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        'Disconnect from Strava',
        style: Theme.of(context).listTileTheme.titleTextStyle?.copyWith(color: context.colors.warning),
      ),
      onTap: () {
        context.read<AppHaptics>().warning();
        // Captured here because this tile is removed once disconnected.
        final stravaState = context.read<StravaState>();
        final reviewState = context.read<StravaActivityReviewState>();
        final messenger = ScaffoldMessenger.of(context);

        showConfirmationDialog(
          context,
          message: 'Disconnect Strava and delete the data 282 got from it? Munros you already added stay.',
          onConfirm: () async {
            final disconnected = await stravaState.disconnect();
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  disconnected
                      ? 'Strava disconnected and your Strava data deleted.'
                      : "Couldn't disconnect Strava. Please try again.",
                ),
              ),
            );
            if (disconnected) await reviewState.loadPendingReviews();
          },
        );
      },
    );
  }
}
