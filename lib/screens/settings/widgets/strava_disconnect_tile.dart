import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaDisconnectTile extends StatefulWidget {
  const StravaDisconnectTile({super.key});

  @override
  State<StravaDisconnectTile> createState() => _StravaDisconnectTileState();
}

class _StravaDisconnectTileState extends State<StravaDisconnectTile> {
  bool _isDisconnecting = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        'Disconnect from Strava',
        style: Theme.of(context).listTileTheme.titleTextStyle?.copyWith(color: context.colors.warning),
      ),
      trailing: _isDisconnecting
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : null,
      enabled: !_isDisconnecting,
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
            if (mounted) setState(() => _isDisconnecting = true);
            final disconnected = await stravaState.disconnect();
            if (mounted) setState(() => _isDisconnecting = false);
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
