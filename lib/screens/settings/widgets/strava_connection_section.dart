import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/settings/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaConnectionSection extends StatelessWidget {
  const StravaConnectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final stravaState = context.watch<StravaState>();
    final status = stravaState.connectionStatus;
    final connectedAt = stravaState.connection?.connectedAt;
    final textTheme = Theme.of(context).textTheme;
    final mutedStyle = textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);
    final isConnected = status == StravaConnectionStatus.connected && connectedAt != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Strava', style: textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(
          '282 checks your Strava activities, including private ones, for Munros you have passed. '
          'Nothing is ticked off until you confirm it. Disconnecting deletes the data 282 got from Strava.',
          style: mutedStyle,
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: AnimatedSize(
            duration: context.motion.base,
            curve: context.motion.standard,
            child: Column(
              children: [
                if (status == StravaConnectionStatus.connected)
                  ListTile(
                    title: Text(switch (status) {
                      StravaConnectionStatus.initial => 'Checking connection',
                      StravaConnectionStatus.connected => 'Connected',
                      StravaConnectionStatus.disconnected => 'Not connected',
                      StravaConnectionStatus.error => 'Not connected',
                    }),
                    trailing: status == StravaConnectionStatus.initial
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : null,
                    subtitle: isConnected
                        ? Text('Since ${DateFormat('d MMM yyyy').format(connectedAt.toLocal())}', style: mutedStyle)
                        : null,
                  ),
                if (isConnected) ...[
                  const Divider(indent: 15, endIndent: 15),
                  const StravaDisconnectTile(),
                ],
              ],
            ),
          ),
        ),
        if (status == StravaConnectionStatus.disconnected || status == StravaConnectionStatus.error) ...[
          const SizedBox(height: 16),
          ConnectWithStravaButton(
            onPressed: () => context.read<StravaState>().connectWithStrava(
              userId: context.read<UserState>().currentUser?.uid ?? '',
            ),
          ),
        ],
      ],
    );
  }
}
