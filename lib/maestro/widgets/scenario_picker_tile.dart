import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';

class ScenarioPickerTile extends StatelessWidget {
  const ScenarioPickerTile({
    super.key,
    required this.scenario,
    required this.loading,
    required this.onSelected,
  });

  final MaestroScenario scenario;
  final bool loading;
  final ValueChanged<MaestroScenario> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      button: true,
      identifier: 'scenario_${scenario.key}',
      child: ListTile(
        dense: true,
        title: Text(scenario.title, style: textTheme.titleMedium),
        subtitle: Text(
          scenario.description,
          style: textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
        ),
        trailing: loading ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator()) : null,
        onTap: () => onSelected(scenario),
      ),
    );
  }
}
