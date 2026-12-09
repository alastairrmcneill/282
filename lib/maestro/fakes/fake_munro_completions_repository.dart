import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeMunroCompletionsRepository implements MunroCompletionsRepository {
  FakeMunroCompletionsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<void> create(List<MunroCompletion> munroCompletions) {
    return _backend.run('munroCompletions.create', () {
      for (final completion in munroCompletions) {
        completion.id ??= _backend.newId('completion');
        completion.dateTimeCreated ??= DateTime.now();
        _backend.completions.add(completion);
      }
    });
  }

  @override
  Future<List<MunroCompletion>> getUserMunroCompletions({required String userId}) {
    return _backend.run('munroCompletions.getUserMunroCompletions', () {
      return _backend.completions.where((c) => c.userId == userId).toList();
    });
  }

  @override
  Future<List<MunroCompletion>> getMunroCompletionsFromUserList({required List<String> userIds}) {
    return _backend.run('munroCompletions.getMunroCompletionsFromUserList', () {
      return _backend.completions.where((c) => userIds.contains(c.userId)).toList();
    });
  }

  @override
  Future<void> delete({required String munroCompletionId}) {
    return _backend.run('munroCompletions.delete', () {
      _backend.completions.removeWhere((c) => c.id == munroCompletionId);
    });
  }

  @override
  Future<void> deleteByMunroIdsAndPostId({required List<int> munroIds, required String postId}) {
    return _backend.run('munroCompletions.deleteByMunroIdsAndPostId', () {
      _backend.completions.removeWhere((c) => c.postId == postId && munroIds.contains(c.munroId));
    });
  }

  @override
  Future<void> updateByMunroIdsAndPostId({
    required List<int> munroIds,
    required String postId,
    required DateTime dateTimeCompleted,
    DateTime? completionDate,
    TimeOfDay? completionStartTime,
    Duration? completionDuration,
  }) {
    return _backend.run('munroCompletions.updateByMunroIdsAndPostId', () {
      for (final completion in _backend.completions.where((c) => c.postId == postId && munroIds.contains(c.munroId))) {
        completion.dateTimeCompleted = dateTimeCompleted;
        completion.completionDate = completionDate;
        completion.completionStartTime = completionStartTime;
        completion.completionDuration = completionDuration;
      }
    });
  }
}
