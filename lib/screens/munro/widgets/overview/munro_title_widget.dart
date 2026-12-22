import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/munro/widgets/overview/munro_name_copy_text.dart';

class MunroTitle extends StatelessWidget {
  final Munro munro;
  const MunroTitle({super.key, required this.munro});

  @override
  Widget build(BuildContext context) {
    final settingsState = context.read<SettingsState>();

    final textTheme = Theme.of(context).textTheme;
    final double spacing = 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: MediaQuery.sizeOf(context).width - 115,
          child: MunroNameCopyText(name: munro.name),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.star_rounded, size: 18, color: context.colors.starColor),
            const SizedBox(width: 2),
            Text(
              (munro.averageRating ?? 0).toStringAsFixed(1),
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Text(
              '•',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Text(
              settingsState.metricHeight
                  ? '${munro.meters.thousandsSeparator()} m'
                  : '${munro.feet.thousandsSeparator()} ft',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Text(
              '•',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Text(
              munro.area,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Text(
              '•',
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            SizedBox(width: spacing),
            Icon(PhosphorIconsRegular.personSimpleHike, size: 16, color: Colors.white),
            const SizedBox(width: 2),
            Text(
              munro.totalSummitCount.thousandsSeparator(),
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
