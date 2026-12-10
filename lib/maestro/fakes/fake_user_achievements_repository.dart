import 'package:two_eight_two/maestro/backend/achievement_progress.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeUserAchievementsRepository implements UserAchievementsRepository {
  FakeUserAchievementsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<List<Achievement>> getUserAchievements({required String userId}) {
    return _backend.run('achievements.getUserAchievements', () => _achievementsFor(userId));
  }

  @override
  Future<Achievement?> getLatestMunroChallengeAchievement({required String userId}) {
    return _backend.run('achievements.getLatestMunroChallengeAchievement', () {
      final challenges = _achievementsFor(userId).where((a) => a.type == AchievementTypes.annualGoal).toList()
        ..sort((a, b) => (b.criteriaValue ?? '').compareTo(a.criteriaValue ?? ''));
      return challenges.isEmpty ? null : challenges.first;
    });
  }

  @override
  Future<void> updateUserAchievement({required Achievement achievement}) {
    return _backend.run('achievements.updateUserAchievement', () {
      for (final stored in _backend.achievements.where((a) => a.achievementId == achievement.achievementId)) {
        stored.annualTarget = achievement.annualTarget;
        stored.acknowledgedAt = achievement.acknowledgedAt;
      }
    });
  }

  List<Achievement> _achievementsFor(String userId) {
    final progress = AchievementProgress(munros: _backend.munros, completions: _backend.completions);
    final achievements = _backend.achievements.where((a) => a.userId == userId).toList();
    achievements.forEach(progress.apply);
    return achievements;
  }
}
