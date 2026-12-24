import 'package:two_eight_two/support/app_haptics.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/auth/auth_home_screen.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/munro/helpers/log_climb_navigation.dart';
import 'package:two_eight_two/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class MunroBottomButtons extends StatelessWidget {
  final Munro munro;
  final bool isBagged;
  const MunroBottomButtons({super.key, required this.munro, required this.isBagged});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: CtaButton(
            scale: 0.97,
            onPressed: () {
              if (context.read<AuthState>().currentUserId == null) {
                Navigator.pushNamed(
                  context,
                  AuthHomeScreen.route,
                  arguments: const AuthHomeScreenArgs(gateSource: 'munro_log_climb'),
                );
                return;
              }
              navigateToLogClimb(context: context, munro: munro);
            },
            child: Text(isBagged ? 'Log Another Climb' : 'Log A Climb'),
          ),
        ),
        PrimaryIconButton(
          analyticsEvent: AnalyticsEvent.walkHighlandsMunroLinkClicked,
          analyticsProperties: {
            AnalyticsProp.munroId: munro.id,
            AnalyticsProp.munroName: munro.name,
          },
          onPressed: () async {
            try {
              await launchUrl(
                Uri.parse(munro.link),
              );
            } on Exception catch (error, stackTrace) {
              if (!context.mounted) return;
              context.read<Logger>().logPossibleNetworkError('Failed to open link', error, stackTrace: stackTrace);
              context.read<AppHaptics>().light();
              Clipboard.setData(ClipboardData(text: munro.link));
              showSnackBar(context, 'Copied link. Go to browser to open.');
            }
          },
          icon: Icon(PhosphorIconsRegular.arrowSquareOut),
        ),
        PrimaryIconButton(
          analyticsEvent: AnalyticsEvent.munroStartingPointClicked,
          analyticsProperties: {
            AnalyticsProp.munroId: munro.id,
            AnalyticsProp.munroName: munro.name,
          },
          onPressed: () async {
            try {
              await launchUrl(
                Uri.parse(munro.startingPointURL),
              );
            } on Exception catch (error, stackTrace) {
              if (!context.mounted) return;
              context.read<Logger>().logPossibleNetworkError('Failed to open link', error, stackTrace: stackTrace);
              context.read<AppHaptics>().light();
              Clipboard.setData(ClipboardData(text: munro.startingPointURL));
              showSnackBar(context, 'Copied link. Go to browser to open.');
            }
          },
          icon: Icon(PhosphorIconsRegular.mapPin),
        ),
      ],
    );
  }
}
