import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeSavedListMunroRepository implements SavedListMunroRepository {
  FakeSavedListMunroRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future create({required SavedListMunro savedListMunro}) {
    return _backend.run('savedListMunros.create', () {
      _replaceMunroIds(savedListMunro.savedListId, (ids) => {...ids, savedListMunro.munroId}.toList());
    });
  }

  @override
  Future delete({required String savedListId, required int munroId}) {
    return _backend.run('savedListMunros.delete', () {
      _replaceMunroIds(savedListId, (ids) => ids.where((id) => id != munroId).toList());
    });
  }

  void _replaceMunroIds(String savedListId, List<int> Function(List<int>) update) {
    final index = _backend.savedLists.indexWhere((l) => l.uid == savedListId);
    if (index == -1) return;
    final list = _backend.savedLists[index];
    _backend.savedLists[index] = list.copy(munroIds: update(list.munroIds));
  }
}
