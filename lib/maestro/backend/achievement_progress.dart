import 'package:two_eight_two/models/models.dart';

/// Recomputes achievement progress from completions, mirroring what the
/// `vu_user_achievement_progress` view does server-side.
class AchievementProgress {
  final List<Munro> munros;
  final List<MunroCompletion> completions;

  const AchievementProgress({required this.munros, required this.completions});

  void apply(Achievement achievement) {
    final progress = _progressFor(achievement);
    achievement.progress = progress;
    if (achievement.type == AchievementTypes.annualGoal) {
      final target = achievement.annualTarget ?? 0;
      achievement.completed = target > 0 && progress >= target;
    } else {
      achievement.completed = progress >= (achievement.criteriaCount ?? 1);
    }
  }

  int _progressFor(Achievement achievement) {
    final userCompletions = completions.where((c) => c.userId == achievement.userId).toList();
    final completedIds = userCompletions.map((c) => c.munroId).toSet();
    final count = achievement.criteriaCount ?? 0;

    switch (achievement.type) {
      case AchievementTypes.totalCount:
        return completedIds.length;
      case AchievementTypes.annualGoal:
        final year = int.tryParse(achievement.criteriaValue ?? '') ?? DateTime.now().year;
        return userCompletions.where((c) => c.dateTimeCompleted.year == year).map((c) => c.munroId).toSet().length;
      case AchievementTypes.areaGoal:
        return munros.where((m) => m.area == achievement.criteriaValue && completedIds.contains(m.id)).length;
      case AchievementTypes.nameGoal:
        return munros
            .where((m) => m.name.startsWith(achievement.criteriaValue ?? '') && completedIds.contains(m.id))
            .length;
      case AchievementTypes.highestMunros:
        final highest = [...munros]..sort((a, b) => b.meters.compareTo(a.meters));
        return highest.take(count).where((m) => completedIds.contains(m.id)).length;
      case AchievementTypes.lowestMunros:
        final lowest = [...munros]..sort((a, b) => a.meters.compareTo(b.meters));
        return lowest.take(count).where((m) => completedIds.contains(m.id)).length;
      case AchievementTypes.multiMunroDay:
        final perDay = <DateTime, Set<int>>{};
        for (final c in userCompletions) {
          final day = DateTime(c.dateTimeCompleted.year, c.dateTimeCompleted.month, c.dateTimeCompleted.day);
          perDay.putIfAbsent(day, () => {}).add(c.munroId);
        }
        final best = perDay.values.fold<int>(0, (max, ids) => ids.length > max ? ids.length : max);
        return best > count ? count : best;
      case AchievementTypes.monthlyMunro:
        return userCompletions.map((c) => c.dateTimeCompleted.month).toSet().length;
      default:
        return 0;
    }
  }
}
