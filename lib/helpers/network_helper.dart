import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

bool isTransientNetworkError(Object error) {
  if (error is SocketException ||
      error is OSError ||
      error is HandshakeException ||
      error is TimeoutException ||
      error is HttpException ||
      error is ClientException) {
    return true;
  }

  final message = error.toString().toLowerCase();
  const transientMarkers = [
    'clientexception',
    'socketexception',
    'handshakeexception',
    'connection closed',
    'connection reset',
    'connection terminated',
    'connection refused',
    'failed host lookup',
    'network-request-failed',
    'network error',
    // FCM's own transient "Google Play services unreachable" signal — retrying
    // later (e.g. on the next token refresh) resolves it without user action.
    'service_not_available',
    'fcm registration failed',
    // iOS in-app browser couldn't load the page, usually no signal.
    'error while launching',
    'operation timed out',
    'software caused connection abort',
    "can't assign requested address",
    'nodename nor servname provided',
    'no address associated with hostname',
  ];

  return transientMarkers.any(message.contains);
}

/// The API gateway gave up waiting on the backend. Worth retrying, but not a
/// device connectivity problem, so still reported if it persists.
bool isGatewayError(Object error) =>
    error is PostgrestException && const {'502', '503', '504'}.contains(error.code);

Future<T> withNetworkRetry<T>(
  Future<T> Function() action, {
  int retries = 2,
  Duration delay = const Duration(milliseconds: 400),
}) async {
  var attempt = 0;
  while (true) {
    try {
      return await action();
    } catch (error) {
      if (attempt >= retries || !(isTransientNetworkError(error) || isGatewayError(error))) rethrow;
      attempt++;
      await Future.delayed(delay * attempt);
    }
  }
}
