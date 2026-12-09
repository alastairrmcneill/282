import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> create({required AppUser appUser}) {
    return _backend.run('users.create', () {
      _backend.users[appUser.uid!] = appUser;
    });
  }

  @override
  Future<void> update({required AppUser appUser}) {
    return _backend.run('users.update', () {
      _backend.users[appUser.uid!] = appUser;
    });
  }

  @override
  Future deleteUserWithUID({required String uid}) {
    return _backend.run('users.deleteUserWithUID', () {
      _backend.users.remove(uid);
      _backend.posts.removeWhere((p) => p.authorId == uid);
      _backend.completions.removeWhere((c) => c.userId == uid);
      _backend.follows.removeWhere((f) => f.sourceId == uid || f.targetId == uid);
      _backend.savedLists.removeWhere((l) => l.userId == uid);
    });
  }

  @override
  Future<AppUser?> readUserFromUid({required String uid}) {
    return _backend.run('users.readUserFromUid', () => _withCompletionCount(_backend.users[uid]));
  }

  @override
  Future<List<AppUser>> readUsersByName({
    required String searchTerm,
    required List<String> excludedAuthorIds,
    int offset = 0,
  }) {
    return _backend.run('users.readUsersByName', () {
      final term = searchTerm.toLowerCase();
      final matches = _backend.users.values
          .where((u) => (u.searchName ?? '').contains(term) && !excludedAuthorIds.contains(u.uid))
          .toList()
        ..sort((a, b) => (a.searchName ?? '').compareTo(b.searchName ?? ''));
      return _backend.page(matches, offset: offset, pageSize: 30).map((u) => _withCompletionCount(u)!).toList();
    });
  }

  @override
  Future<List<AppUser>> readUsersFromUids({required List<String> uids}) {
    return _backend.run('users.readUsersFromUids', () {
      return uids.map((uid) => _withCompletionCount(_backend.users[uid])).whereType<AppUser>().toList();
    });
  }

  AppUser? _withCompletionCount(AppUser? user) {
    if (user == null) return null;
    return user.copyWith(munrosCompleted: _backend.completedMunroIds(user.uid!).length);
  }
}
