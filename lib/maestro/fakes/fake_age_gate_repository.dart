import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeAgeGateRepository implements AgeGateRepository {
  FakeAgeGateRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<int?> requestDeclaredAgeRange() => _backend.run('ageGate.requestDeclaredAgeRange', () => _backend.declaredAge);
}
