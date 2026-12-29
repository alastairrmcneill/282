import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';

import 'package:two_eight_two/widgets/widgets.dart';

class StravaConnectBottomSheet extends StatelessWidget {
  const StravaConnectBottomSheet({super.key});

  static Future<void> show(BuildContext context) async {
    final appFlagsRepository = context.read<AppFlagsRepository>();
    await showAppBottomSheet(
      context: context,
      builder: (context) => StravaConnectBottomSheet(),
    );
    await appFlagsRepository.setShowStravaConnect(false);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<UserState>().currentUser?.uid ?? '';
    final munrosCount = context.read<MunroCompletionState>().completedMunroIds.length;

    return AppBottomSheet(
      padding: EdgeInsets.symmetric(horizontal: 20),
      children: [
        SizedBox(height: 8),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.colors.stravaOrange,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: SvgPicture.asset('assets/icons/strava_solid_white.svg'),
            ),
            SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: context.colors.stravaBackground,
                borderRadius: BorderRadius.all(
                  Radius.circular(100),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: Text(
                  'NEW IN 282',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.colors.stravaOrange),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Text(
          'Never log a hill by hand again',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 12),
        Text(
          'Connect Strava and every walk you record from now on gets checked against all 282 summits. When it finds one, 282 asks you to confirm it. That\'s the whole job.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        StravaFeatureTile(
          icon: PhosphorIconsRegular.lockSimple,
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyLarge,
              children: [
                TextSpan(text: 'Your '),
                TextSpan(
                  text: '$munrosCount logged Munro${munrosCount == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: ' stay exactly as they are'),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),
        StravaFeatureTile(
          icon: PhosphorIconsRegular.checkCircle,
          child: Text(
            'Nothing is ever ticked off without you confirming it',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        SizedBox(height: 24),
        ConnectWithStravaButton(
          onPressed: () async {
            final connectionStatus = await context.read<StravaState>().connectWithStrava(userId: userId);

            if (context.mounted && connectionStatus == StravaConnectionStatus.connected) {
              Navigator.of(context).pushReplacementNamed(StravaConnectedScreen.route);
            }
            return connectionStatus;
          },
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Not just now',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }
}
