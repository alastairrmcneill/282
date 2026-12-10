import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/maestro_error_overlay.dart';
import 'package:two_eight_two/maestro/widgets/maestro_scenario_app.dart';
import 'package:two_eight_two/maestro/widgets/scenario_picker_app.dart';

/// Shows the scenario picker, then the app seeded for the chosen scenario.
/// A scenario is chosen once per launch: flows relaunch the app to switch.
class MaestroHarnessApp extends StatefulWidget {
  const MaestroHarnessApp({super.key, required this.reporter, this.loader});

  final MaestroErrorReporter reporter;
  final ScenarioLoader? loader;

  @override
  State<MaestroHarnessApp> createState() => _MaestroHarnessAppState();
}

class _MaestroHarnessAppState extends State<MaestroHarnessApp> {
  MaestroScenario? _loading;
  LoadedScenario? _loaded;

  Future<void> _start(MaestroScenario scenario) async {
    if (_loading != null) return;
    setState(() => _loading = scenario);

    final loaded = await (widget.loader ?? ScenarioLoader(rootBundle)).load(scenario);
    widget.reporter.reportLoggedErrors = loaded.setup.reportLoggedErrors;
    if (mounted) setState(() => _loaded = loaded);
  }

  @override
  Widget build(BuildContext context) {
    final loaded = _loaded;
    return MaestroErrorOverlay(
      reporter: widget.reporter,
      child: loaded == null
          ? ScenarioPickerApp(loading: _loading, onSelected: _start)
          : MaestroScenarioApp(loaded: loaded, reporter: widget.reporter),
    );
  }
}
