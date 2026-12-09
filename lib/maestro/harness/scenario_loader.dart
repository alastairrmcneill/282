import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/backend/fixture_builder.dart';
import 'package:two_eight_two/maestro/backend/fixture_ids.dart';
import 'package:two_eight_two/maestro/backend/munro_fixtures.dart';
import 'package:two_eight_two/maestro/harness/loaded_scenario.dart';
import 'package:two_eight_two/maestro/harness/maestro_scenario.dart';
import 'package:two_eight_two/maestro/harness/scenario_setup.dart';

/// Resets device state and seeds a fresh fake backend for [scenario], so a
/// run never depends on what a previous run left behind.
class ScenarioLoader {
  const ScenarioLoader(this._bundle);

  final AssetBundle _bundle;

  Future<LoadedScenario> load(MaestroScenario scenario) async {
    final setup = ScenarioSetup.of(scenario);

    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();
    for (final entry in setup.preferences.entries) {
      await _write(preferences, entry.key, entry.value);
    }

    final backend = FakeBackend(config: setup.backendConfig, munros: await MunroFixtures.load(_bundle))
      ..declaredAge = setup.declaredAge
      ..remoteConfig = setup.remoteConfig;
    FixtureBuilder(backend, setup.spec).seed();
    backend.currentUserId = setup.signedIn ? FixtureIds.currentUserId : null;

    return LoadedScenario(
      scenario: scenario,
      setup: setup,
      backend: backend,
      preferences: preferences,
      packageInfo: await PackageInfo.fromPlatform(),
    );
  }

  Future<void> _write(SharedPreferences preferences, String key, Object value) {
    return switch (value) {
      bool() => preferences.setBool(key, value),
      int() => preferences.setInt(key, value),
      double() => preferences.setDouble(key, value),
      String() => preferences.setString(key, value),
      _ => throw ArgumentError.value(value, key, 'Unsupported preference type'),
    };
  }
}
