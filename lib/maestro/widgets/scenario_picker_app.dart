import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/scenario_picker_screen.dart';
import 'package:two_eight_two/support/theme.dart';

class ScenarioPickerApp extends StatelessWidget {
  const ScenarioPickerApp({super.key, required this.loading, required this.onSelected});

  final MaestroScenario? loading;
  final ValueChanged<MaestroScenario> onSelected;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MyTheme.lightTheme,
      home: ScenarioPickerScreen(loading: loading, onSelected: onSelected),
    );
  }
}
