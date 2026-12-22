import 'package:two_eight_two/support/app_haptics.dart';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/munro/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/saved/widgets/widgets.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class MunroSliverAppBar extends StatefulWidget {
  final Munro munro;
  final String? heroTag;
  const MunroSliverAppBar({super.key, required this.munro, this.heroTag});

  @override
  State<MunroSliverAppBar> createState() => _MunroSliverAppBarState();
}

class _MunroSliverAppBarState extends State<MunroSliverAppBar> {
  double _collapseRatio = 0.0;

  void _showActionsDialog(BuildContext context, {required Munro munro}) {
    final munroCompletionState = context.read<MunroCompletionState>();

    bool summited = munroCompletionState.munroCompletions.where((mc) => mc.munroId == munro.id).isNotEmpty;

    final items = [
      ActionMenuItems(
        title: "Send Feedback",
        onPressed: () async {
          try {
            final packageInfo = await PackageInfo.fromPlatform();
            final devicePlugin = DeviceInfoPlugin();
            String deviceModel = 'Unknown';
            String osVersion = 'Unknown';

            if (Platform.isIOS) {
              final iosInfo = await devicePlugin.iosInfo;
              deviceModel = iosInfo.utsname.machine;
              osVersion = 'iOS ${iosInfo.systemVersion}';
            } else if (Platform.isAndroid) {
              final androidInfo = await devicePlugin.androidInfo;
              deviceModel = androidInfo.model;
              osVersion = 'Android ${androidInfo.version.release}';
            }

            if (!context.mounted) return;
            final userId = context.read<UserState>().currentUser?.uid ?? 'Unknown';
            final now = DateTime.now().toUtc();
            final body =
                '[Write your message here]\n\n\n---\n'
                'App: v${packageInfo.version} (${packageInfo.buildNumber})\n'
                'Date: ${now.toIso8601String().split('.').first} UTC\n'
                'User ID: $userId\n\n'
                'Device: $deviceModel\n'
                'OS: $osVersion';

            final uri = Uri(
              scheme: 'mailto',
              path: 'alastair.r.mcneill@gmail.com',
              query: 'subject=${Uri.encodeComponent('282 Feedback')}&body=${Uri.encodeComponent(body)}',
            );

            await launchUrl(uri);
          } on Exception catch (error, stackTrace) {
            if (!context.mounted) return;
            context.read<Logger>().error(error.toString(), stackTrace: stackTrace);
            context.read<AppHaptics>().light();
            Clipboard.setData(ClipboardData(text: "alastair.r.mcneill@gmail.com"));
            showSnackBar(context, 'Copied email address. Go to email app to send.');
          }
        },
      ),
      if (summited)
        ActionMenuItems(
          title: "Unbag Munro",
          isDestructive: true,
          onPressed: () async {
            Navigator.of(context).pushNamed(
              MunroSummitsScreen.route,
              arguments: MunroSummitsScreenArgs(munro: munro),
            );
          },
        ),
    ];
    showActionSheet(context, items);
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthState>().currentUserId;

    return SliverAppBar(
      backgroundColor: context.colors.background,
      expandedHeight: 300.0,
      floating: false,
      pinned: true,
      leadingWidth: 16 + 40,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
        child: SliverAppBarButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(PhosphorIconsRegular.caretLeft),
        ),
      ),
      centerTitle: true,
      title: Opacity(
        opacity: ((_collapseRatio - 0.8) / 0.2).clamp(0.0, 1.0),
        child: Text(
          widget.munro.name,
          maxLines: 2,
          textAlign: TextAlign.left,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.1),
        ),
      ),
      actions: [
        SliverAppBarMultiButton(
          buttons: [
            SliverAppBarButtonItem(
              analyticsEvent: AnalyticsEvent.munroSaveButtonClicked,
              onPressed: () async {
                if (userId == null) {
                  Navigator.pushNamed(
                    context,
                    AuthHomeScreen.route,
                    arguments: const AuthHomeScreenArgs(gateSource: 'munro_complete_flow'),
                  );
                } else {
                  await SaveMunroBottomSheet.show(context, munroId: widget.munro.id);
                }
              },
              icon: Icon(PhosphorIconsRegular.bookmarkSimple),
            ),
            SliverAppBarButtonItem(
              analyticsEvent: AnalyticsEvent.munroSharePressed,
              onPressed: () async {
                final link = await context.read<ShareState>().createMunroLink(
                  munroId: widget.munro.id,
                  munroName: widget.munro.name,
                );

                if (link == null) {
                  showSnackBar(context, 'Failed to share link.');
                  return;
                }

                await SharePlus.instance.share(ShareParams(text: 'Check out ${widget.munro.name} - $link'));
              },
              icon: Icon(PhosphorIconsRegular.shareNetwork),
            ),
            SliverAppBarButtonItem(
              analyticsEvent: AnalyticsEvent.munroMoreOptionsPressed,
              analyticsProperties: {AnalyticsProp.munroId: widget.munro.id.toString()},
              onPressed: () async {
                _showActionsDialog(context, munro: widget.munro);
              },
              icon: Icon(PhosphorIconsBold.dotsThreeVertical),
            ),
          ],
        ),
        const SizedBox(width: 16),
      ],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topPadding = MediaQuery.of(context).padding.top;
          final collapsedHeight = kToolbarHeight + topPadding;
          final expandedHeight = 300.0 + topPadding;
          final ratio = ((expandedHeight - constraints.biggest.height) / (expandedHeight - collapsedHeight)).clamp(
            0.0,
            1.0,
          );
          if (ratio != _collapseRatio) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _collapseRatio = ratio);
            });
          }
          return FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            background: MunroHeroImage(
              tag: widget.heroTag ?? 'munro_${widget.munro.id}-detail',
              content: MunroHeroContent(
                imageUrl: widget.munro.pictureURL,
                titleBottom: 24,
                title: MunroTitle(munro: widget.munro),
              ),
            ),
          );
        },
      ),
    );
  }
}
