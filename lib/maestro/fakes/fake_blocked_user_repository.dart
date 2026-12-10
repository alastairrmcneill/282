import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeBlockedUserRepository implements BlockedUserRepository {
  FakeBlockedUserRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> blockUser({required BlockedUserRelationship blockedUserRelationship}) {
    return _backend.run('blockedUsers.blockUser', () {
      _backend.blockedUsers.add(blockedUserRelationship);
    });
  }

  @override
  Future<List<String>> getBlockedUsersForUid({required String userId}) {
    return _backend.run('blockedUsers.getBlockedUsersForUid', () {
      return _backend.blockedUsers.where((b) => b.userId == userId).map((b) => b.blockedUserId).toList();
    });
  }
}
