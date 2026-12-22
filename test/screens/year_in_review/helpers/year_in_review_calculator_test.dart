import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';

Munro _munro(int id, {String area = 'Area A', int meters = 1000}) => Munro(
      id: id,
      name: 'Munro $id',
      extra: null,
      area: area,
      meters: meters,
      section: '1',
      region: 'Region',
      feet: (meters * 3.28084).toInt(),
      lat: 0,
      lng: 0,
      link: '',
      description: '',
      pictureURL: '',
      startingPointURL: '',
      commonlyClimbedWith: [],
      totalSummitCount: 0,
    );

MunroClimb _climb(Munro munro, DateTime date, {Duration? duration}) =>
    MunroClimb(munro: munro, date: date, duration: duration);

Achievement _achievement({required String type, String? criteriaValue, int? criteriaCount, int? annualTarget}) =>
    Achievement(
      userId: 'user',
      achievementId: 'a',
      dateTimeCreated: DateTime(2026),
      name: '',
      description: '',
      type: type,
      criteriaValue: criteriaValue,
      criteriaCount: criteriaCount,
      annualTarget: annualTarget,
      progress: 0,
      completed: false,
    );

void main() {
  final munroA = _munro(1, meters: 1345);
  final munroB = _munro(2, meters: 900);
  final munroC = _munro(3, area: 'Area B', meters: 1100);

  group('toClimbs', () {
    test('pairs each completion with its munro and skips unknown munros', () {
      final completions = [
        MunroCompletion(userId: 'u', munroId: 1, dateTimeCompleted: DateTime(2026, 3, 1)),
        MunroCompletion(userId: 'u', munroId: 99, dateTimeCompleted: DateTime(2026, 3, 1)),
      ];

      final climbs = YearInReviewCalculator.toClimbs(completions, [munroA, munroB]);

      expect(climbs.length, 1);
      expect(climbs.first.munro, munroA);
    });
  });

  group('climbsInYear / climbsBeforeYear', () {
    final climbs = [
      _climb(munroA, DateTime(2026, 6, 1)),
      _climb(munroB, DateTime(2025, 6, 1)),
      _climb(munroC, DateTime(2026, 1, 1)),
      _climb(munroC, DateTime(2027, 1, 1)),
    ];

    test('climbsInYear keeps only that year, sorted by date', () {
      final result = YearInReviewCalculator.climbsInYear(climbs, 2026);
      expect(result.map((c) => c.munro.id), [3, 1]);
    });

    test('climbsBeforeYear ignores the review year and later years', () {
      final result = YearInReviewCalculator.climbsBeforeYear(climbs, 2026);
      expect(result.map((c) => c.munro.id), [2]);
    });
  });

  test('newMunroCount counts munros not climbed in earlier years', () {
    final before = [_climb(munroA, DateTime(2025, 1, 1))];
    final thisYear = [
      _climb(munroA, DateTime(2026, 1, 1)),
      _climb(munroB, DateTime(2026, 2, 1)),
      _climb(munroB, DateTime(2026, 3, 1)),
    ];

    expect(YearInReviewCalculator.newMunroCount(thisYear, before), 1);
  });

  test('totalHeightMeters counts repeat climbs', () {
    final climbs = [_climb(munroA, DateTime(2026)), _climb(munroA, DateTime(2026))];
    expect(YearInReviewCalculator.totalHeightMeters(climbs), 2690);
  });

  test('timeOnTheHill treats missing durations as zero', () {
    final climbs = [
      _climb(munroA, DateTime(2026), duration: const Duration(hours: 5)),
      _climb(munroB, DateTime(2026)),
    ];
    expect(YearInReviewCalculator.timeOnTheHill(climbs), const Duration(hours: 5));
  });

  test('monthlyCounts buckets climbs by month', () {
    final climbs = [
      _climb(munroA, DateTime(2026, 1, 5)),
      _climb(munroB, DateTime(2026, 1, 20)),
      _climb(munroC, DateTime(2026, 12, 31)),
    ];

    final counts = YearInReviewCalculator.monthlyCounts(climbs);

    expect(counts.length, 12);
    expect(counts.first, 2);
    expect(counts.last, 1);
    expect(counts.sublist(1, 11).every((count) => count == 0), isTrue);
  });

  test('uniqueMunrosByHeight is highest first with no duplicates', () {
    final climbs = [_climb(munroB, DateTime(2026)), _climb(munroA, DateTime(2026)), _climb(munroA, DateTime(2026))];
    expect(YearInReviewCalculator.uniqueMunrosByHeight(climbs), [munroA, munroB]);
  });

  group('days', () {
    test('groups climbs on the same calendar day even at different times', () {
      final climbs = [
        _climb(munroA, DateTime(2026, 6, 21, 9)),
        _climb(munroB, DateTime(2026, 6, 21, 14)),
        _climb(munroC, DateTime(2026, 7, 1, 10)),
      ];

      final days = YearInReviewCalculator.days(climbs);

      expect(days.length, 2);
      expect(days.first.date, DateTime(2026, 6, 21));
      expect(days.first.munrosClimbed, [munroA, munroB]);
    });

    test('biggestDay picks the day with most climbs, earliest on a tie', () {
      final days = [
        YearInReviewDay(date: DateTime(2026, 1, 1), munrosClimbed: [munroA]),
        YearInReviewDay(date: DateTime(2026, 2, 1), munrosClimbed: [munroA, munroB]),
        YearInReviewDay(date: DateTime(2026, 3, 1), munrosClimbed: [munroB, munroC]),
      ];

      expect(YearInReviewCalculator.biggestDay(days).date, DateTime(2026, 2, 1));
    });
  });

  group('areas', () {
    final allMunros = [munroA, munroB, munroC];

    test('only includes areas climbed in this year, with before / new split', () {
      final areas = YearInReviewCalculator.areas(
        allMunros: allMunros,
        climbsThisYear: [_climb(munroA, DateTime(2026)), _climb(munroB, DateTime(2026))],
        climbsBefore: [_climb(munroA, DateTime(2025)), _climb(munroC, DateTime(2025))],
      );

      expect(areas.length, 1);
      final area = areas.single;
      expect(area.name, 'Area A');
      expect(area.areaTotal, 2);
      expect(area.munrosClimbedThisYear, 2);
      expect(area.newMunrosThisYear, 1);
      expect(area.munrosClimbedTotal, 2);
      expect(area.munrosClimbedBefore, 1);
      expect(area.completedThisYear, isTrue);
    });

    test('topAreaThisYear picks most climbed this year, first on a tie', () {
      YearInReviewArea area(String name, int climbed) => YearInReviewArea(
            name: name,
            munrosClimbedThisYear: climbed,
            newMunrosThisYear: 0,
            munrosClimbedTotal: climbed,
            areaTotal: 10,
          );

      expect(YearInReviewCalculator.topAreaThisYear([]), isNull);
      expect(YearInReviewCalculator.topAreaThisYear([area('X', 2), area('Y', 5), area('Z', 5)])?.name, 'Y');
    });
  });

  test('milestonesReached returns milestones passed this year, largest first', () {
    final reached = YearInReviewCalculator.milestonesReached(
      milestones: [10, 50, 100, 150],
      uniqueBefore: 40,
      uniqueByYearEnd: 120,
    );
    expect(reached, [100, 50]);
  });

  group('achievements', () {
    test('annualGoal finds the target for the matching year, or null', () {
      final achievements = [
        _achievement(type: AchievementTypes.annualGoal, criteriaValue: '2025', annualTarget: 10),
        _achievement(type: AchievementTypes.annualGoal, criteriaValue: '2026', annualTarget: 30),
      ];

      expect(YearInReviewCalculator.annualGoal(achievements, 2026), 30);
      expect(YearInReviewCalculator.annualGoal(achievements, 2024), isNull);
    });

    test('totalCountMilestones ignores other types and missing counts', () {
      final achievements = [
        _achievement(type: AchievementTypes.totalCount, criteriaCount: 50),
        _achievement(type: AchievementTypes.totalCount),
        _achievement(type: AchievementTypes.annualGoal, criteriaCount: 99),
      ];

      expect(YearInReviewCalculator.totalCountMilestones(achievements), [50]);
    });
  });

  group('build', () {
    final community = YearInReviewCommunity(
      totalMunrosClimbed: 100,
      percentile: 80,
      climberCount: 10,
      mostClimbedMunroId: 2,
    );

    test('throws when nothing was climbed in the year', () {
      expect(
        () => YearInReviewCalculator.build(
          year: 2026,
          allMunros: [munroA],
          completions: [MunroCompletion(userId: 'u', munroId: 1, dateTimeCompleted: DateTime(2025))],
          achievements: [],
          community: community,
        ),
        throwsStateError,
      );
    });

    test('assembles the review from completions', () {
      final review = YearInReviewCalculator.build(
        year: 2026,
        allMunros: [munroA, munroB, munroC],
        completions: [
          MunroCompletion(userId: 'u', munroId: 1, dateTimeCompleted: DateTime(2025, 5, 1)),
          MunroCompletion(userId: 'u', munroId: 1, dateTimeCompleted: DateTime(2026, 3, 1, 9)),
          MunroCompletion(userId: 'u', munroId: 2, dateTimeCompleted: DateTime(2026, 3, 1, 13)),
          MunroCompletion(userId: 'u', munroId: 3, dateTimeCompleted: DateTime(2026, 8, 10)),
        ],
        achievements: [],
        community: community,
      );

      expect(review.munrosClimbedThisYear, 3);
      expect(review.uniqueMunrosClimbedTotal, 3);
      expect(review.newMunrosThisYear, 2);
      expect(review.daysInTheHills, 2);
      expect(review.highestMunroThisYear, munroA);
      expect(review.lowestMunroThisYear, munroB);
      expect(review.biggestDayInTheHills?.munrosClimbed.length, 2);
      expect(review.lastDayInTheHills?.date, DateTime(2026, 8, 10));
      expect(review.communityMostClimbedMunro, munroB);
      expect(review.annualGoal, isNull);
    });
  });
}
