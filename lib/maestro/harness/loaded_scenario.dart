import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/harness/maestro_scenario.dart';
import 'package:two_eight_two/maestro/harness/scenario_setup.dart';

class LoadedScenario {
  const LoadedScenario({
    required this.scenario,
    required this.setup,
    required this.backend,
    required this.preferences,
    required this.packageInfo,
  });

  final MaestroScenario scenario;
  final ScenarioSetup setup;
  final FakeBackend backend;
  final SharedPreferences preferences;
  final PackageInfo packageInfo;
}
