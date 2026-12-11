import 'package:two_eight_two/models/models.dart';

class MunroClimb {
  final Munro munro;
  final DateTime date;
  final Duration? duration;

  const MunroClimb({required this.munro, required this.date, this.duration});
}

class YearInReviewCalculator {
  static const int totalMunros = 282;
  static const double _feetPerMeter = 3.28084;

  static List<MunroClimb> toClimbs(List<MunroCompletion> completions, List<Munro> allMunros) {
    final munrosById = {for (final munro in allMunros) munro.id: munro};
    return completions
        .where((completion) => munrosById.containsKey(completion.munroId))
        .map(
          (completion) => MunroClimb(
            munro: munrosById[completion.munroId]!,
            date: completion.dateTimeCompleted,
            duration: completion.completionDuration,
          ),
        )
        .toList();
  }

  static List<MunroClimb> climbsInYear(List<MunroClimb> climbs, int year) {
    return climbs.where((climb) => climb.date.year == year).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  static List<MunroClimb> climbsBeforeYear(List<MunroClimb> climbs, int year) {
    return climbs.where((climb) => climb.date.year < year).toList();
  }

  static Set<int> uniqueMunroIds(List<MunroClimb> climbs) {
    return climbs.map((climb) => climb.munro.id).toSet();
  }

  static int newMunroCount(List<MunroClimb> climbsThisYear, List<MunroClimb> climbsBefore) {
    return uniqueMunroIds(climbsThisYear).difference(uniqueMunroIds(climbsBefore)).length;
  }

  static int totalHeightMeters(List<MunroClimb> climbs) {
    return climbs.fold(0, (sum, climb) => sum + climb.munro.meters);
  }

  static int metersToFeet(int meters) {
    return (meters * _feetPerMeter).toInt();
  }

  static Duration timeOnTheHill(List<MunroClimb> climbs) {
    return climbs.fold(Duration.zero, (sum, climb) => sum + (climb.duration ?? Duration.zero));
  }

  static List<int> monthlyCounts(List<MunroClimb> climbs) {
    final counts = List.filled(12, 0);
    for (final climb in climbs) {
      counts[climb.date.month - 1]++;
    }
    return counts;
  }

  static List<Munro> uniqueMunrosByHeight(List<MunroClimb> climbs) {
    final munros = {for (final climb in climbs) climb.munro.id: climb.munro}.values.toList();
    munros.sort((a, b) => b.meters.compareTo(a.meters));
    return munros;
  }

  /// Climbs grouped by calendar day, in date order.
  static List<YearInReviewDay> days(List<MunroClimb> climbs) {
    final munrosByDay = <DateTime, List<Munro>>{};
    for (final climb in climbs) {
      final day = DateTime(climb.date.year, climb.date.month, climb.date.day);
      munrosByDay.putIfAbsent(day, () => []).add(climb.munro);
    }
    final days =
        munrosByDay.entries.map((entry) => YearInReviewDay(date: entry.key, munrosClimbed: entry.value)).toList();
    days.sort((a, b) => a.date.compareTo(b.date));
    return days;
  }

  /// The day with the most climbs. Ties go to the earliest day.
  static YearInReviewDay biggestDay(List<YearInReviewDay> days) {
    return days.reduce((biggest, day) => day.munrosClimbed.length > biggest.munrosClimbed.length ? day : biggest);
  }

  static List<YearInReviewArea> areas({
    required List<Munro> allMunros,
    required List<MunroClimb> climbsThisYear,
    required List<MunroClimb> climbsBefore,
  }) {
    final idsThisYear = uniqueMunroIds(climbsThisYear);
    final idsBefore = uniqueMunroIds(climbsBefore);
    final idsByYearEnd = idsThisYear.union(idsBefore);

    final munrosByArea = <String, List<Munro>>{};
    for (final munro in allMunros) {
      munrosByArea.putIfAbsent(munro.area, () => []).add(munro);
    }

    final areas = <YearInReviewArea>[];
    for (final entry in munrosByArea.entries) {
      final idsInArea = entry.value.map((munro) => munro.id).toSet();
      final climbedThisYear = idsInArea.intersection(idsThisYear);
      if (climbedThisYear.isEmpty) continue;

      areas.add(
        YearInReviewArea(
          name: entry.key,
          areaTotal: idsInArea.length,
          munrosClimbedThisYear: climbedThisYear.length,
          newMunrosThisYear: climbedThisYear.difference(idsBefore).length,
          munrosClimbedTotal: idsInArea.intersection(idsByYearEnd).length,
        ),
      );
    }

    areas.sort((a, b) => b.munrosClimbedTotal.compareTo(a.munrosClimbedTotal));
    return areas;
  }

  /// The area with the most munros climbed this year. Ties go to the first in the list.
  static YearInReviewArea? topAreaThisYear(List<YearInReviewArea> areas) {
    YearInReviewArea? top;
    for (final area in areas) {
      if (top == null || area.munrosClimbedThisYear > top.munrosClimbedThisYear) top = area;
    }
    return top;
  }

  /// Milestones passed this year, largest first.
  static List<int> milestonesReached({
    required List<int> milestones,
    required int uniqueBefore,
    required int uniqueByYearEnd,
  }) {
    final reached = milestones.where((milestone) => milestone > uniqueBefore && milestone <= uniqueByYearEnd).toList();
    reached.sort((a, b) => b.compareTo(a));
    return reached;
  }

  static int? annualGoal(List<Achievement> achievements, int year) {
    return achievements
        .where((a) => a.type == AchievementTypes.annualGoal && a.criteriaValue == year.toString())
        .map((a) => a.annualTarget)
        .firstOrNull;
  }

  static List<int> totalCountMilestones(List<Achievement> achievements) {
    return achievements
        .where((a) => a.type == AchievementTypes.totalCount && a.criteriaCount != null)
        .map((a) => a.criteriaCount!)
        .toList();
  }

  static YearInReview build({
    required int year,
    required List<Munro> allMunros,
    required List<MunroCompletion> completions,
    required List<Achievement> achievements,
    required YearInReviewCommunity community,
  }) {
    final allClimbs = toClimbs(completions, allMunros);
    final climbsThisYear = climbsInYear(allClimbs, year);
    if (climbsThisYear.isEmpty) throw StateError('No munros climbed in $year');

    final climbsBefore = climbsBeforeYear(allClimbs, year);
    final uniqueBefore = uniqueMunroIds(climbsBefore).length;
    final uniqueByYearEnd = uniqueMunroIds([...climbsBefore, ...climbsThisYear]).length;
    final byHeight = uniqueMunrosByHeight(climbsThisYear);
    final daysThisYear = days(climbsThisYear);
    final heightMeters = totalHeightMeters(climbsThisYear);

    return YearInReview(
      year: year,
      munrosClimbedThisYear: climbsThisYear.length,
      munrosClimbedTotal: climbsBefore.length + climbsThisYear.length,
      uniqueMunrosClimbedThisYear: uniqueMunroIds(climbsThisYear).length,
      uniqueMunrosClimbedTotal: uniqueByYearEnd,
      newMunrosThisYear: newMunroCount(climbsThisYear, climbsBefore),
      totalHeightMeters: heightMeters,
      totalHeightFeet: metersToFeet(heightMeters),
      daysInTheHills: daysThisYear.length,
      timeOnTheHill: timeOnTheHill(climbsThisYear),
      monthlyMunros: monthlyCounts(climbsThisYear),
      highestMunroThisYear: byHeight.first,
      lowestMunroThisYear: byHeight.last,
      firstDayInTheHills: daysThisYear.first,
      lastDayInTheHills: daysThisYear.last,
      biggestDayInTheHills: biggestDay(daysThisYear),
      community: community,
      communityMostClimbedMunro: allMunros.where((munro) => munro.id == community.mostClimbedMunroId).firstOrNull,
      areas: areas(allMunros: allMunros, climbsThisYear: climbsThisYear, climbsBefore: climbsBefore),
      milestonesReached: milestonesReached(
        milestones: totalCountMilestones(achievements),
        uniqueBefore: uniqueBefore,
        uniqueByYearEnd: uniqueByYearEnd,
      ),
      annualGoal: annualGoal(achievements, year),
    );
  }
}
