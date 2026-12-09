import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeFollowersRepository implements FollowersRepository {
  FakeFollowersRepository(this._backend);

  final FakeBackend _backend;

  static const _pageSize = 20;

  @override
  Future<bool> relationshipExists({required String sourceId, required String targetId}) {
    return _backend.run(
      'followers.relationshipExists',
      () => _backend.isFollowing(sourceId: sourceId, targetId: targetId),
    );
  }

  @override
  Future create({required FollowingRelationship followingRelationship}) {
    return _backend.run('followers.create', () {
      if (_backend.isFollowing(sourceId: followingRelationship.sourceId, targetId: followingRelationship.targetId)) {
        return;
      }
      _backend.follows.add(FollowingRelationship(
        sourceId: followingRelationship.sourceId,
        targetId: followingRelationship.targetId,
      ));
    });
  }

  @override
  Future delete({required String sourceId, required String targetId}) {
    return _backend.run('followers.delete', () {
      _backend.follows.removeWhere((f) => f.sourceId == sourceId && f.targetId == targetId);
    });
  }

  @override
  Future<List<FollowingRelationship>> getFollowersFromUid({
    required String targetId,
    required List<String> excludedUserIds,
    int offset = 0,
  }) {
    return _backend.run('followers.getFollowersFromUid', () {
      final followers = _backend.follows
          .where((f) => f.targetId == targetId && !excludedUserIds.contains(f.sourceId))
          .map(_backend.followView)
          .toList()
        ..sort((a, b) => (a.sourceDisplayName ?? '').compareTo(b.sourceDisplayName ?? ''));
      return _backend.page(followers, offset: offset, pageSize: _pageSize);
    });
  }

  @override
  Future<List<FollowingRelationship>> getFollowingFromUid({
    required String sourceId,
    required List<String> excludedUserIds,
    int offset = 0,
  }) {
    return _backend.run('followers.getFollowingFromUid', () {
      return _backend.page(_following(sourceId, excludedUserIds), offset: offset, pageSize: _pageSize);
    });
  }

  @override
  Future<List<FollowingRelationship>> getAllFollowingFromUid({
    required String sourceId,
    required List<String> excludedUserIds,
  }) {
    return _backend.run('followers.getAllFollowingFromUid', () => _following(sourceId, excludedUserIds));
  }

  @override
  Future<List<FollowingRelationship>> searchFollowing({
    required String sourceId,
    required String searchTerm,
    int offset = 0,
  }) {
    return _backend.run('followers.searchFollowing', () {
      final matches = _following(sourceId, const [])
          .where((f) => (f.targetSearchName ?? '').contains(searchTerm.toLowerCase()))
          .toList();
      return _backend.page(matches, offset: offset, pageSize: _pageSize);
    });
  }

  List<FollowingRelationship> _following(String sourceId, List<String> excludedUserIds) {
    return _backend.follows
        .where((f) => f.sourceId == sourceId && !excludedUserIds.contains(f.targetId))
        .map(_backend.followView)
        .toList()
      ..sort((a, b) => (a.targetDisplayName ?? '').compareTo(b.targetDisplayName ?? ''));
  }
}
