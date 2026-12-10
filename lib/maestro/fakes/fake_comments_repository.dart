import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeCommentsRepository implements CommentsRepository {
  FakeCommentsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<Comment> create({required Comment comment}) {
    return _backend.run('comments.create', () {
      final created = comment.copyWith(uid: _backend.newId('comment'));
      _backend.comments.add(created);
      return _backend.commentView(created);
    });
  }

  @override
  Future<void> update({required Comment comment}) {
    return _backend.run('comments.update', () {
      final index = _backend.comments.indexWhere((c) => c.uid == comment.uid);
      if (index != -1) _backend.comments[index] = comment;
    });
  }

  @override
  Future<List<Comment>> readPostComments({
    required String postId,
    required List<String> excludedAuthorIds,
    int offset = 0,
  }) {
    return _backend.run('comments.readPostComments', () {
      final comments = _backend.comments
          .where((c) => c.postId == postId && !excludedAuthorIds.contains(c.authorId))
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return _backend.page(comments, offset: offset, pageSize: 10).map(_backend.commentView).toList();
    });
  }

  @override
  Future deleteComment({required Comment comment}) {
    return _backend.run('comments.deleteComment', () {
      _backend.comments.removeWhere((c) => c.uid == comment.uid);
    });
  }
}
