import 'package:firebase_core/firebase_core.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/config/app_config.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/widgets.dart';

/// Entry point for the Maestro end-to-end tests in `.maestro/`. Runs the real
/// app against an in-memory fake backend, seeded for whichever scenario is
/// tapped on the start screen. Build it in debug mode: layout overflows are
/// only reported in debug builds.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reporter = MaestroErrorReporter()..install();

  try {
    await Firebase.initializeApp();
  } catch (error) {
    // Nothing in the harness talks to Firebase; this only keeps native plugins happy.
    debugPrint('[maestro] Firebase not initialised: $error');
  }
  MapboxOptions.setAccessToken(AppConfig.fromEnvironment().mapboxToken);

  runApp(MaestroHarnessApp(reporter: reporter));
}
