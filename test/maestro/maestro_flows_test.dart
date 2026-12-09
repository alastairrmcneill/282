import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'maestro_flow_runner.dart';
import 'maestro_test_driver.dart';

/// Dry-runs `.maestro/app_flows.yaml` (or the flow in `MAESTRO_FLOW`) against the app in `flutter test`, to
/// catch a flow that no longer matches the app before it gets to a device. Maestro still has to run the flows
/// on a phone to check how they look.
void main() {
  setUpAll(MaestroTestDriver.setUpAll);

  final flow = Platform.environment['MAESTRO_FLOW'] ?? '.maestro/app_flows.yaml';

  testWidgets('$flow steps through the app', (tester) async {
    final driver = MaestroTestDriver(tester);
    final runner = MaestroFlowRunner(driver);

    try {
      await runner.runFile(flow);
    } finally {
      await driver.finish();
      if (runner.overflows.isNotEmpty) {
        // ignore: avoid_print
        print('Overflows to check on a device (test fonts measure differently):\n  ${runner.overflows.join('\n  ')}');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 45)));
}
