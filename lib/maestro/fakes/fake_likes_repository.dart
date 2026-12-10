import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeLikesRepository implements LikesRepository {
  FakeLikesRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future create({required Like like}) {
    return _backend.run('likes.create', () {
      if (_backend.likes.any((l) => l.postId == like.postId && l.userId == like.userId)) return;
      _backend.likes.add(like.copyWith(uid: _backend.newId('like'), dateTimeCreated: DateTime.now()));
    });
  }

  @override
  Future delete({required String postId, required String userId}) {
    return _backend.run('likes.delete', () {
      _backend.likes.removeWhere((l) => l.postId == postId && l.userId == userId);
    });
  }

  @override
  Future<Set<String>> getLikedPostIds({required String userId, required List<Post> posts}) {
    return _backend.run('likes.getLikedPostIds', () {
      final postIds = posts.map((p) => p.uid).toSet();
      return _backend.likes.where((l) => l.userId == userId && postIds.contains(l.postId)).map((l) => l.postId).toSet();
    });
  }

  @override
  Future<List<Like>> readPostLikes({
    required String postId,
    required List<String>? excludedUserIds,
    int offset = 0,
  }) {
    return _backend.run('likes.readPostLikes', () {
      final likes = _backend.likes
          .where((l) => l.postId == postId && !(excludedUserIds ?? const []).contains(l.userId))
          .toList()
        ..sort((a, b) => (b.dateTimeCreated ?? DateTime(0)).compareTo(a.dateTimeCreated ?? DateTime(0)));
      return _backend.page(likes, offset: offset, pageSize: 30).map(_backend.likeView).toList();
    });
  }
}
