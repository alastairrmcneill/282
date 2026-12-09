import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeSavedListRepository implements SavedListRepository {
  FakeSavedListRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<SavedList> create({required SavedList savedList}) {
    return _backend.run('savedLists.create', () {
      final created = savedList.copy(uid: _backend.newId('saved-list'), dateTimeCreated: DateTime.now());
      _backend.savedLists.add(created);
      return created;
    });
  }

  @override
  Future<SavedList?> readFromUid({required String uid}) {
    return _backend.run('savedLists.readFromUid', () {
      final matches = _backend.savedLists.where((l) => l.uid == uid);
      return matches.isEmpty ? null : matches.first;
    });
  }

  @override
  Future<List<SavedList>> readFromUserUid({required String userUid}) {
    return _backend.run('savedLists.readFromUserUid', () {
      return _backend.savedLists.where((l) => l.userId == userUid).toList()
        ..sort((a, b) => (b.dateTimeCreated ?? DateTime(0)).compareTo(a.dateTimeCreated ?? DateTime(0)));
    });
  }

  @override
  Future<void> update({required SavedList savedList}) {
    return _backend.run('savedLists.update', () {
      final index = _backend.savedLists.indexWhere((l) => l.uid == savedList.uid);
      if (index != -1) _backend.savedLists[index] = savedList;
    });
  }

  @override
  Future<void> deleteFromUid({required String uid}) {
    return _backend.run('savedLists.deleteFromUid', () {
      _backend.savedLists.removeWhere((l) => l.uid == uid);
    });
  }
}
