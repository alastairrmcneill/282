class FakeBackendConfig {
  final Duration latency;
  final bool failAll;

  /// Operation-name prefixes (e.g. `auth.`) that keep working when [failAll]
  /// is set, so the app can still boot far enough to show its error states.
  final Set<String> alwaysSucceed;

  const FakeBackendConfig({
    this.latency = const Duration(milliseconds: 150),
    this.failAll = false,
    this.alwaysSucceed = const {},
  });

  bool shouldFail(String operation) => failAll && !alwaysSucceed.any(operation.startsWith);
}
