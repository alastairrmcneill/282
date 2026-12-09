import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:two_eight_two/helpers/helpers.dart';

/// Collects errors that should fail a Maestro run so the harness can show
/// them on screen. Layout overflows are only reported by debug builds, as
/// FlutterErrors, and would otherwise never be visible to Maestro.
class MaestroErrorReporter extends ChangeNotifier {
  final List<String> _errors = [];

  List<String> get errors => List.unmodifiable(_errors);

  bool reportLoggedErrors = false;

  void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      if (_isIgnored(details.exception, library: details.library)) return;
      _record(details.exceptionAsString());
    };
    PlatformDispatcher.instance.onError = (error, stackTrace) {
      debugPrint('[maestro] Uncaught error: $error\n$stackTrace');
      if (!_isIgnored(error)) _record(error.toString());
      return true;
    };
  }

  void recordLoggedError(String message) {
    if (reportLoggedErrors) _record(message);
  }

  bool _isIgnored(Object error, {String? library}) {
    // Fixture images are real URLs, so a flaky network must not fail the run.
    if (library == 'image resource service') return true;
    return isTransientNetworkError(error);
  }

  void _record(String message) {
    _errors.add(message.trim());
    // Errors are often raised mid-layout or paint, when listeners can't rebuild.
    SchedulerBinding.instance.addPostFrameCallback((_) => notifyListeners());
    SchedulerBinding.instance.scheduleFrame();
  }
}
