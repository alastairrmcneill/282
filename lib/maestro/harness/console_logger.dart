import 'package:flutter/foundation.dart';
import 'package:two_eight_two/logging/logging.dart';

/// Logger used by the Maestro harness: prints to the console instead of
/// Sentry and forwards error-level logs to [onError] so unexpected failures
/// in scenarios that should succeed are surfaced on screen.
class ConsoleLogger implements Logger {
  ConsoleLogger({this.onError});

  final void Function(String message)? onError;

  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Map<String, Object?>? context}) {
    final details = error == null ? message : '$message: $error';
    debugPrint('[maestro] ERROR $details');
    onError?.call(details);
  }

  @override
  void fatal(Object error, {StackTrace? stackTrace, Map<String, Object?>? context}) {
    debugPrint('[maestro] FATAL $error');
    onError?.call(error.toString());
  }

  @override
  void info(String message, {Map<String, Object?>? context}) => debugPrint('[maestro] INFO $message');

  @override
  void identify(String userId) => debugPrint('[maestro] identify $userId');

  @override
  void clearUser() => debugPrint('[maestro] clearUser');
}
