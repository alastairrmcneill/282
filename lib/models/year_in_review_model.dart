import 'package:two_eight_two/models/models.dart';

class YearInReviewDay {
  final DateTime date;
  final List<Munro> munros;

  const YearInReviewDay({required this.date, required this.munros});
}

class YearInReviewArea {
  final String area;
  final int munroCount;
  final int areaTotal;
  final int baggedBefore;
  final int newMunros;

  const YearInReviewArea({
    required this.area,
    required this.munroCount,
    required this.areaTotal,
    required this.baggedBefore,
    required this.newMunros,
  });

  int get baggedByYearEnd => baggedBefore + newMunros;
  int get repeatMunros => munroCount - newMunros;
  bool get completedThisYear => areaTotal > 0 && baggedByYearEnd >= areaTotal && baggedBefore < areaTotal;
}

class YearInReviewSummit {
  final Munro munro;
  final DateTime date;

  const YearInReviewSummit({required this.munro, required this.date});
}

class YearInReview {
  final int year;
  final int totalSummits;
  final int uniqueMunros;
  final int newMunros;
  final int totalBaggedAtYearEnd;
  final int totalMeters;
  final int totalFeet;
  final int daysOnHill;
  final List<int> monthlyCounts;
  final YearInReviewDay? biggestDay;
  final Munro? highestMunro;
  final YearInReviewSummit? firstSummit;
  final YearInReviewSummit? latestSummit;
  final List<YearInReviewArea> areas;
  final List<String> areasCompleted;
  final List<int> milestonesReached;
  final Duration timeOnHill;
  final int? challengeTarget;

  const YearInReview({
    required this.year,
    required this.totalSummits,
    required this.uniqueMunros,
    required this.newMunros,
    required this.totalBaggedAtYearEnd,
    required this.totalMeters,
    required this.totalFeet,
    required this.daysOnHill,
    required this.monthlyCounts,
    required this.biggestDay,
    required this.highestMunro,
    required this.firstSummit,
    required this.latestSummit,
    required this.areas,
    required this.areasCompleted,
    required this.milestonesReached,
    required this.timeOnHill,
    required this.challengeTarget,
  });

  bool get isEmpty => totalSummits == 0;
  int get repeatMunros => uniqueMunros - newMunros;
  bool get hasChallenge => (challengeTarget ?? 0) > 0;
  bool get challengeCompleted => hasChallenge && totalSummits >= challengeTarget!;

  int? get busiestMonth {
    if (isEmpty) return null;
    int best = 0;
    for (int i = 1; i < monthlyCounts.length; i++) {
      if (monthlyCounts[i] > monthlyCounts[best]) best = i;
    }
    return best + 1;
  }

  int get busiestMonthCount => busiestMonth == null ? 0 : monthlyCounts[busiestMonth! - 1];
  int get activeMonths => monthlyCounts.where((c) => c > 0).length;
}
