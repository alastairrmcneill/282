import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class _Repository extends Fake implements StravaConnectionsRepository {
  bool fails = false;

  @override
  Future<void> disconnect({String? token}) async {
    if (fails) throw Exception('revoke failed');
  }
}

class _ConfigRepository extends Fake implements StravaMatchingConfigRepository {}

class _MunroState extends Fake implements MunroState {}

class _Logger extends Fake implements Logger {
  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Map<String, Object?>? context}) {}
}

void main() {
  test('disconnect reports failure and only marks disconnected on success', () async {
    final repository = _Repository()..fails = true;
    final state = StravaState(repository, _ConfigRepository(), _MunroState(), _Logger());

    expect(await state.disconnect(), isFalse);
    expect(state.connectionStatus, StravaConnectionStatus.initial);

    repository.fails = false;
    expect(await state.disconnect(), isTrue);
    expect(state.connectionStatus, StravaConnectionStatus.disconnected);
  });
}
