import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/harness/harness.dart';
import 'package:two_eight_two/support/theme.dart';

/// Lists the errors [reporter] has caught. Flows assert that the
/// `maestro_error_banner` id is never visible, so any overflow, uncaught
/// exception or unexpected logged error fails the run with a screenshot of it.
class MaestroErrorBanner extends StatelessWidget {
  const MaestroErrorBanner({super.key, required this.reporter});

  final MaestroErrorReporter reporter;

  static const _maxShown = 3;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: reporter,
      builder: (context, _) {
        final errors = reporter.errors;
        if (errors.isEmpty) return const SizedBox.shrink();

        final shown = errors.take(_maxShown).map((error) => '• ${_firstLines(error)}').join('\n');
        final more = errors.length > _maxShown ? '\n…and ${errors.length - _maxShown} more' : '';

        return Theme(
          data: MyTheme.lightTheme,
          child: Builder(
            builder: (context) {
              final colorScheme = Theme.of(context).colorScheme;
              return IgnorePointer(
                child: Semantics(
                  container: true,
                  identifier: 'maestro_error_banner',
                  child: Material(
                    color: colorScheme.error,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Maestro caught ${errors.length} Flutter error(s):\n$shown$more',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onError),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  static String _firstLines(String error) {
    final lines = error.split('\n').where((line) => line.trim().isNotEmpty).take(3).join(' ');
    return lines.length > 280 ? '${lines.substring(0, 280)}…' : lines;
  }
}
