class FakeBackendException implements Exception {
  final String operation;

  const FakeBackendException(this.operation);

  @override
  String toString() => 'FakeBackendException: $operation failed (simulated by the Maestro harness)';
}
