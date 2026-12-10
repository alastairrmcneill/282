import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/backend/fake_backend_exception.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<Profile> getProfileFromUserId({required String userId}) {
    return _backend.run('profiles.getProfileFromUserId', () {
      final user = _backend.users[userId];
      if (user == null) throw const FakeBackendException('profiles.getProfileFromUserId (no such user)');

      final year = DateTime.now().year;
      final annualGoal = _backend.achievements.where((a) =>
          a.userId == userId && a.type == AchievementTypes.annualGoal && a.criteriaValue == year.toString());
      final completedThisYear = _backend.completions
          .where((c) => c.userId == userId && c.dateTimeCompleted.year == year)
          .map((c) => c.munroId)
          .toSet()
          .length;

      return Profile(
        id: user.uid,
        firstName: user.firstName,
        lastName: user.lastName,
        displayName: user.displayName,
        searchName: user.searchName,
        profilePictureURL: user.profilePictureURL,
        bio: user.bio,
        appVersion: user.appVersion,
        platform: user.platform,
        signInMethod: user.signInMethod,
        dateTimeCreated: user.dateCreated,
        profileVisibility: user.profileVisibility,
        followersCount: _backend.follows.where((f) => f.targetId == userId).length,
        followingCount: _backend.follows.where((f) => f.sourceId == userId).length,
        annualGoalTarget: annualGoal.isEmpty ? null : annualGoal.first.annualTarget,
        annualGoalProgress: annualGoal.isEmpty ? null : completedThisYear,
        annualGoalId: annualGoal.isEmpty ? null : annualGoal.first.achievementId,
        annualGoalYear: annualGoal.isEmpty ? null : year,
        munrosCompleted: _backend.completedMunroIds(userId).length,
      );
    });
  }
}
