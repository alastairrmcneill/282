import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/maestro/widgets/maestro_error_banner.dart';

/// Pins [MaestroErrorBanner] over everything [child] draws, including dialogs.
class MaestroErrorOverlay extends StatelessWidget {
  const MaestroErrorOverlay({super.key, required this.reporter, required this.child});

  final MaestroErrorReporter reporter;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MaestroErrorBanner(reporter: reporter),
            ),
          ],
        ),
      ),
    );
  }
}
