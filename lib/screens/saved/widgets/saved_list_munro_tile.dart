import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/munro_model.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class SavedListMunroTile extends StatelessWidget {
  final Munro munro;
  final String heroTag;
  final Future<void> Function()? onDelete;
  const SavedListMunroTile({super.key, required this.munro, required this.heroTag, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final settingsState = context.read<SettingsState>();
    final textTheme = Theme.of(context).textTheme;
    return PressableScale(
      scale: 0.98,
      child: GestureDetector(
        onTap: () {
          context.read<AppHaptics>().selection();
          Navigator.of(context).pushNamed(
            MunroScreen.route,
            arguments: MunroScreenArgs(munro: munro, heroTag: heroTag),
          );
        },
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: context.colors.border, width: 0.65),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: MunroHeroImage(
                      tag: heroTag,
                      listRadius: BorderRadius.circular(8),
                      content: MunroHeroContent(imageUrl: munro.pictureURL),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(munro.name, style: textTheme.titleLarge),
                    Row(
                      children: [
                        Text(
                          settingsState.metricHeight
                              ? "${munro.meters.thousandsSeparator()}m"
                              : "${munro.feet.thousandsSeparator()}ft",
                          style: textTheme.bodySmall?.copyWith(color: context.colors.textSubtitle),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text('•', style: textTheme.bodySmall?.copyWith(color: context.colors.textSubtitle)),
                        ),
                        Text(
                          munro.area,
                          style: textTheme.bodySmall?.copyWith(color: context.colors.textSubtitle),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                iconSize: 16,
                icon: Icon(
                  PhosphorIconsRegular.x,
                  color: context.colors.textMuted,
                ),
                onPressed: () {
                  context.read<AppHaptics>().success();
                  onDelete?.call();
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
