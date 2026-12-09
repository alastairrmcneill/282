import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/scenario_picker_tile.dart';

class ScenarioPickerScreen extends StatelessWidget {
  const ScenarioPickerScreen({super.key, required this.loading, required this.onSelected});

  final MaestroScenario? loading;
  final ValueChanged<MaestroScenario> onSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('282 Maestro scenarios')),
      body: ListView(
        children: [
          for (final scenario in MaestroScenario.values)
            ScenarioPickerTile(
              scenario: scenario,
              loading: loading == scenario,
              onSelected: onSelected,
            ),
        ],
      ),
    );
  }
}
