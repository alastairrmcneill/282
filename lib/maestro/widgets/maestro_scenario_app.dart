import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/app.dart';
import 'package:two_eight_two/app_providers.dart';
import 'package:two_eight_two/config/app_config.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/maestro_text_scale.dart';

/// The real [App] with the real global states, backed by fake repositories.
class MaestroScenarioApp extends StatelessWidget {
  const MaestroScenarioApp({super.key, required this.loaded, required this.reporter});

  final LoadedScenario loaded;
  final MaestroErrorReporter reporter;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<Logger>(create: (_) => ConsoleLogger(onError: reporter.recordLoggedError)),
        ...buildMaestroRepositories(
          loaded.backend,
          loaded.preferences,
          loaded.packageInfo,
          longText: loaded.setup.spec.longText,
        ),
        ...buildGlobalStates(AppEnvironment.dev),
      ],
      child: MaestroTextScale(
        scale: loaded.setup.textScale,
        child: const App(environment: AppEnvironment.dev),
      ),
    );
  }
}
