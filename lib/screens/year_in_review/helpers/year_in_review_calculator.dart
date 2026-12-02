import 'package:two_eight_two/models/models.dart';

class YearInReviewCalculator {
  static const List<int> milestones = [1, 5, 10, 25, 50, 82, 100, 150, 182, 200, 250, 282];

  static YearInReview calculate({
    required int year,
    required List<MunroCompletion> completions,
    required List<Munro> munros,
    required List<Achievement> achievements,
  }) {
    final munroById = {for (final m in munros) m.id: m};

    final sorted = [...completions]..sort((a, b) => a.dateTimeCompleted.compareTo(b.dateTimeCompleted));
    final yearCompletions =
        sorted.where((c) => _localDate(c).year == year && munroById.containsKey(c.munroId)).toList();

    final baggedBefore = sorted.where((c) => _localDate(c).year < year).map((c) => c.munroId).toSet();
    final baggedByYearEnd = {...baggedBefore, ...yearCompletions.map((c) => c.munroId)};
    final uniqueThisYear = yearCompletions.map((c) => c.munroId).toSet();

    final monthlyCounts = List<int>.filled(12, 0);
    final Map<DateTime, List<Munro>> byDay = {};
    int totalMeters = 0;
    int totalFeet = 0;

    for (final completion in yearCompletions) {
      final munro = munroById[completion.munroId]!;
      final date = _localDate(completion);
      monthlyCounts[date.month - 1]++;
      byDay.putIfAbsent(DateTime(date.year, date.month, date.day), () => []).add(munro);
      totalMeters += munro.meters;
      totalFeet += munro.feet;
    }

    YearInReviewDay? biggestDay;
    byDay.forEach((date, dayMunros) {
      if (biggestDay == null || dayMunros.length > biggestDay!.munros.length) {
        biggestDay = YearInReviewDay(date: date, munros: dayMunros);
      }
    });

    final yearMunros = uniqueThisYear.map((id) => munroById[id]!).toList();
    final highestMunro = yearMunros.isEmpty ? null : yearMunros.reduce((a, b) => a.meters >= b.meters ? a : b);

    return YearInReview(
      year: year,
      totalSummits: yearCompletions.length,
      uniqueMunros: uniqueThisYear.length,
      newMunros: uniqueThisYear.difference(baggedBefore).length,
      totalBaggedAtYearEnd: baggedByYearEnd.length,
      totalMeters: totalMeters,
      totalFeet: totalFeet,
      daysOnHill: byDay.length,
      monthlyCounts: monthlyCounts,
      biggestDay: biggestDay,
      highestMunro: highestMunro,
      firstSummit: yearCompletions.isEmpty ? null : _summit(yearCompletions.first, munroById),
      latestSummit: yearCompletions.isEmpty ? null : _summit(yearCompletions.last, munroById),
      areas: _areas(yearMunros, munros, baggedBefore),
      areasCompleted: _areasCompleted(munros, baggedBefore, baggedByYearEnd),
      milestonesReached: milestones.where((m) => baggedBefore.length < m && baggedByYearEnd.length >= m).toList(),
      timeOnHill: _timeOnHill(yearCompletions),
      challengeTarget: _challengeTarget(year, achievements),
    );
  }

  static DateTime _localDate(MunroCompletion completion) => completion.dateTimeCompleted.toLocal();

  static YearInReviewSummit _summit(MunroCompletion completion, Map<int, Munro> munroById) {
    return YearInReviewSummit(munro: munroById[completion.munroId]!, date: _localDate(completion));
  }

  static List<YearInReviewArea> _areas(List<Munro> yearMunros, List<Munro> allMunros, Set<int> baggedBefore) {
    final Map<String, int> areaTotals = {};
    final Map<String, int> beforeCounts = {};
    for (final munro in allMunros) {
      areaTotals[munro.area] = (areaTotals[munro.area] ?? 0) + 1;
      if (baggedBefore.contains(munro.id)) beforeCounts[munro.area] = (beforeCounts[munro.area] ?? 0) + 1;
    }

    final Map<String, int> counts = {};
    final Map<String, int> newCounts = {};
    for (final munro in yearMunros) {
      counts[munro.area] = (counts[munro.area] ?? 0) + 1;
      if (!baggedBefore.contains(munro.id)) newCounts[munro.area] = (newCounts[munro.area] ?? 0) + 1;
    }

    final areas = counts.entries
        .map((e) => YearInReviewArea(
              area: e.key,
              munroCount: e.value,
              areaTotal: areaTotals[e.key] ?? e.value,
              baggedBefore: beforeCounts[e.key] ?? 0,
              newMunros: newCounts[e.key] ?? 0,
            ))
        .toList()
      ..sort((a, b) => b.munroCount != a.munroCount ? b.munroCount.compareTo(a.munroCount) : a.area.compareTo(b.area));
    return areas;
  }

  static List<String> _areasCompleted(List<Munro> munros, Set<int> baggedBefore, Set<int> baggedByYearEnd) {
    final Map<String, List<int>> munroIdsByArea = {};
    for (final munro in munros) {
      munroIdsByArea.putIfAbsent(munro.area, () => []).add(munro.id);
    }

    return munroIdsByArea.entries
        .where((e) => e.value.every(baggedByYearEnd.contains) && !e.value.every(baggedBefore.contains))
        .map((e) => e.key)
        .toList()
      ..sort();
  }

  // Munros logged on the same post share one duration, so count each walk once.
  static Duration _timeOnHill(List<MunroCompletion> yearCompletions) {
    final Map<String, Duration> walks = {};
    for (final completion in yearCompletions) {
      final duration = completion.completionDuration;
      if (duration == null || duration == Duration.zero) continue;
      final key = completion.postId ?? '${completion.dateTimeCompleted.toIso8601String()}-${duration.inSeconds}';
      walks[key] = duration;
    }
    return walks.values.fold(Duration.zero, (total, d) => total + d);
  }

  static int? _challengeTarget(int year, List<Achievement> achievements) {
    for (final achievement in achievements) {
      if (achievement.type == AchievementTypes.annualGoal && achievement.criteriaValue == '$year') {
        return achievement.annualTarget;
      }
    }
    return null;
  }
}
