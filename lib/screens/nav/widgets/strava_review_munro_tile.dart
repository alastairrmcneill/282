import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaReviewMunroTile extends StatelessWidget {
  final MunroMatch munroMatch;
  const StravaReviewMunroTile({super.key, required this.munroMatch});

  @override
  Widget build(BuildContext context) {
    final reviewState = context.watch<StravaActivityReviewState>();
    final metricHeight = context.read<SettingsState>().metricHeight;
    final munro = context.read<MunroState>().munroList.firstWhere((m) => m.id == munroMatch.munroId);
    final height = metricHeight ? '${munro.meters.thousandsSeparator()}m' : '${munro.feet.thousandsSeparator()}ft';

    return SelectableMunroCard(
      name: munro.name,
      subtitle: Text(
        '$height  •  ${munro.area}',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
      ),
      selected: reviewState.selectedMatchIds.contains(munroMatch.id),
      onToggle: () => reviewState.toggleMatchSelection(munroMatch.id),
    );
  }
}
