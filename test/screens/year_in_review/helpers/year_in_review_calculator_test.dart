import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';

Munro _munro(int id, {String area = 'Cairngorms', int meters = 1000, String name = ''}) => Munro(
      id: id,
      name: name.isEmpty ? 'Munro $id' : name,
      extra: '',
      area: area,
      meters: meters,
      section: '',
      region: '',
      feet: (meters * 3.28084).round(),
      lat: 0,
      lng: 0,
      link: '',
      description: '',
      pictureURL: '',
      startingPointURL: '',
      commonlyClimbedWith: [],
      totalSummitCount: 0,
    );

MunroCompletion _completion(int munroId, DateTime date, {String? postId, Duration? duration}) => MunroCompletion(
      userId: 'user',
      munroId: munroId,
      dateTimeCompleted: date,
      postId: postId,
      completionDuration: duration,
    );

Achievement _annualGoal(int year, int target) => Achievement(
      userId: 'user',
      achievementId: 'annualGoal$year',
      dateTimeCreated: DateTime(year),
      name: 'Munro Challenge $year',
      description: '',
      type: AchievementTypes.annualGoal,
      criteriaValue: '$year',
      annualTarget: target,
      progress: 0,
      completed: false,
    );

void main() {
  final munros = [
    _munro(1, area: 'Angus', meters: 1000),
    _munro(2, area: 'Angus', meters: 950),
    _munro(3, area: 'Cairngorms', meters: 1309, name: 'Ben Macdui'),
    _munro(4, area: 'Cairngorms', meters: 1100),
    _munro(5, area: 'Cairngorms', meters: 920),
  ];

  group('YearInReviewCalculator', () {
    test('returns an empty review when nothing was climbed in the year', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [_completion(1, DateTime(2024, 6, 1))],
        munros: munros,
        achievements: [],
      );

      expect(review.isEmpty, true);
      expect(review.busiestMonth, isNull);
      expect(review.totalBaggedAtYearEnd, 1);
      expect(review.firstSummit, isNull);
    });

    test('counts summits, new munros and repeats', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(1, DateTime(2024, 6, 1)),
          _completion(1, DateTime(2025, 3, 1)),
          _completion(2, DateTime(2025, 3, 1)),
          _completion(3, DateTime(2025, 7, 10)),
          _completion(3, DateTime(2025, 9, 10)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.totalSummits, 4);
      expect(review.uniqueMunros, 3);
      expect(review.newMunros, 2);
      expect(review.repeatMunros, 1);
      expect(review.totalBaggedAtYearEnd, 3);
      expect(review.daysOnHill, 3);
      expect(review.totalMeters, 1000 + 950 + 1309 + 1309);
    });

    test('finds busiest month, biggest day, highest munro and first/latest summit', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(4, DateTime(2025, 2, 1)),
          _completion(1, DateTime(2025, 5, 3, 9)),
          _completion(2, DateTime(2025, 5, 3, 13)),
          _completion(3, DateTime(2025, 5, 20)),
          _completion(5, DateTime(2025, 11, 30)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.busiestMonth, 5);
      expect(review.busiestMonthCount, 3);
      expect(review.monthlyCounts[1], 1);
      expect(review.activeMonths, 3);
      expect(review.biggestDay!.munros.map((m) => m.id), [1, 2]);
      expect(review.biggestDay!.date, DateTime(2025, 5, 3));
      expect(review.highestMunro!.name, 'Ben Macdui');
      expect(review.firstSummit!.munro.id, 4);
      expect(review.latestSummit!.munro.id, 5);
    });

    test('ranks areas and detects areas completed during the year', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(1, DateTime(2024, 6, 1)),
          _completion(2, DateTime(2025, 6, 1)),
          _completion(3, DateTime(2025, 6, 2)),
          _completion(4, DateTime(2025, 6, 3)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.areas.first.area, 'Cairngorms');
      expect(review.areas.first.munroCount, 2);
      expect(review.areas.first.areaTotal, 3);
      expect(review.areas.first.baggedBefore, 0);
      expect(review.areas.first.newMunros, 2);
      expect(review.areas.first.completedThisYear, isFalse);

      final angus = review.areas.firstWhere((a) => a.area == 'Angus');
      expect(angus.baggedBefore, 1);
      expect(angus.newMunros, 1);
      expect(angus.baggedByYearEnd, 2);
      expect(angus.completedThisYear, isTrue);
      expect(review.areasCompleted, ['Angus']);
    });

    test('does not count an area completed in a previous year', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(1, DateTime(2024, 6, 1)),
          _completion(2, DateTime(2024, 6, 1)),
          _completion(1, DateTime(2025, 6, 1)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.areasCompleted, isEmpty);
    });

    test('reports total-count milestones crossed during the year', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(1, DateTime(2025, 1, 1)),
          _completion(2, DateTime(2025, 1, 2)),
          _completion(3, DateTime(2025, 1, 3)),
          _completion(4, DateTime(2025, 1, 4)),
          _completion(5, DateTime(2025, 1, 5)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.milestonesReached, [1, 5]);
    });

    test('counts time on the hill once per post', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [
          _completion(1, DateTime(2025, 4, 1), postId: 'a', duration: const Duration(hours: 6)),
          _completion(2, DateTime(2025, 4, 1), postId: 'a', duration: const Duration(hours: 6)),
          _completion(3, DateTime(2025, 8, 1), postId: 'b', duration: const Duration(hours: 4, minutes: 30)),
          _completion(4, DateTime(2025, 8, 2)),
        ],
        munros: munros,
        achievements: [],
      );

      expect(review.timeOnHill, const Duration(hours: 10, minutes: 30));
    });

    test('picks up the annual challenge target for the matching year', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [_completion(1, DateTime(2025, 4, 1)), _completion(2, DateTime(2025, 4, 2))],
        munros: munros,
        achievements: [_annualGoal(2024, 10), _annualGoal(2025, 2)],
      );

      expect(review.challengeTarget, 2);
      expect(review.hasChallenge, true);
      expect(review.challengeCompleted, true);
    });

    test('ignores completions for munros that are not in the munro list', () {
      final review = YearInReviewCalculator.calculate(
        year: 2025,
        completions: [_completion(1, DateTime(2025, 4, 1)), _completion(999, DateTime(2025, 4, 2))],
        munros: munros,
        achievements: [],
      );

      expect(review.totalSummits, 1);
    });
  });
}
