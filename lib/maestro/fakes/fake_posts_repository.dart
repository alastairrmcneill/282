import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakePostsRepository implements PostsRepository {
  FakePostsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<String> create({required Post post}) {
    return _backend.run('posts.create', () {
      final uid = _backend.newId('post');
      _backend.posts.add(post.copyWith(uid: uid, likes: 0, comments: 0));
      return uid;
    });
  }

  @override
  Future update({required Post post}) {
    return _backend.run('posts.update', () {
      final index = _backend.posts.indexWhere((p) => p.uid == post.uid);
      if (index == -1) return;
      // Stored like counts are seeded extras on top of the like rows.
      _backend.posts[index] = post.copyWith(likes: _backend.posts[index].likes, comments: 0);
    });
  }

  @override
  Future<Post?> readPostFromUid({required String uid}) {
    return _backend.run('posts.readPostFromUid', () {
      final matches = _backend.posts.where((p) => p.uid == uid);
      return matches.isEmpty ? null : _backend.postView(matches.first);
    });
  }

  @override
  Future<List<Post>> readPostsFromUserId({required String userId, Post? lastPost}) {
    return _backend.run('posts.readPostsFromUserId', () {
      final viewerId = _backend.currentUserId;
      final posts = _backend.posts.where((p) => p.authorId == userId && _backend.canView(post: p, viewerId: viewerId));
      return _backend.pageOfPosts(posts, lastPost: lastPost);
    });
  }

  @override
  Future<List<Post>> getFriendsFeed({required List<String> excludedAuthorIds, Post? lastPost}) {
    return _backend.run('posts.getFriendsFeed', () {
      final viewerId = _backend.currentUserId;
      final posts = _backend.posts.where((p) =>
          !excludedAuthorIds.contains(p.authorId) &&
          (p.authorId == viewerId ||
              (viewerId != null && _backend.isFollowing(sourceId: viewerId, targetId: p.authorId))) &&
          _backend.canView(post: p, viewerId: viewerId));
      return _backend.pageOfPosts(posts, lastPost: lastPost);
    });
  }

  @override
  Future<List<Post>> getGlobalFeed({required List<String> excludedAuthorIds, Post? lastPost}) {
    return _backend.run('posts.getGlobalFeed', () {
      final posts =
          _backend.posts.where((p) => !excludedAuthorIds.contains(p.authorId) && p.privacy == Privacy.public);
      return _backend.pageOfPosts(posts, lastPost: lastPost);
    });
  }

  @override
  Future deletePostWithUID({required String uid}) {
    return _backend.run('posts.deletePostWithUID', () {
      _backend.posts.removeWhere((p) => p.uid == uid);
      _backend.likes.removeWhere((l) => l.postId == uid);
      _backend.comments.removeWhere((c) => c.postId == uid);
      _backend.pictures.removeWhere((p) => p.postId == uid);
      for (final completion in _backend.completions.where((c) => c.postId == uid)) {
        completion.postId = null;
      }
    });
  }
}
