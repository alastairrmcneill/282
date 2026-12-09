import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeGlobalCompletionCountRepository implements GlobalCompletionCountRepository {
  FakeGlobalCompletionCountRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<int> getGlobalCompletionCount() {
    return _backend.run('globalCompletionCount.getGlobalCompletionCount', () => _backend.globalCompletionCount);
  }
}
