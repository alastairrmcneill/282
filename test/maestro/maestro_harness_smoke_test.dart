import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';

import 'maestro_test_driver.dart';

/// Boots every Maestro scenario straight into the app, a quick check that none of them breaks before a flow
/// gets to it.
void main() {
  setUpAll(MaestroTestDriver.setUpAll);

  for (final scenario in MaestroScenario.values) {
    testWidgets('boots the ${scenario.key} scenario without errors', (tester) async {
      final driver = MaestroTestDriver(tester);
      try {
        await driver.start(scenario);
        await driver.wait(const Duration(seconds: 5));
      } finally {
        await driver.finish();
      }

      // Overflows are left to the flows on a device, as text measures differently with test fonts.
      expect(driver.errors.where((error) => !error.contains('A RenderFlex overflowed')), isEmpty);
    });
  }
}
