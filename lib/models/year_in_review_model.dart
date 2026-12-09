import 'package:two_eight_two/models/models.dart';

class YearInReview {
  final int year;
  final int munrosClimbedThisYear;
  final int munrosClimbedTotal;
  final int uniqueMunrosClimbedThisYear;
  final int uniqueMunrosClimbedTotal;
  final int newMunrosThisYear;
  final int totalHeightMeters;
  final int totalHeightFeet;
  final int daysInTheHills;
  final Duration timeOnTheHill;
  final List<int> monthlyMunros;

  final Munro highestMunroThisYear;
  final Munro lowestMunroThisYear;

  final YearInReviewDay firstDayInTheHills;
  final YearInReviewDay? lastDayInTheHills;
  final YearInReviewDay? biggestDayInTheHills;

  final YearInReviewCommunity community;
  final Munro? communityMostClimbedMunro;

  final List<YearInReviewArea> areas;

  final List<int> milestonesReached;
  final int? annualGoal;

  YearInReview({
    required this.year,
    required this.munrosClimbedThisYear,
    required this.munrosClimbedTotal,
    required this.uniqueMunrosClimbedThisYear,
    required this.uniqueMunrosClimbedTotal,
    required this.newMunrosThisYear,
    required this.totalHeightMeters,
    required this.totalHeightFeet,
    required this.daysInTheHills,
    required this.timeOnTheHill,
    required this.monthlyMunros,
    required this.highestMunroThisYear,
    required this.lowestMunroThisYear,
    required this.firstDayInTheHills,
    required this.lastDayInTheHills,
    required this.biggestDayInTheHills,
    required this.community,
    required this.communityMostClimbedMunro,
    required this.areas,
    required this.milestonesReached,
    required this.annualGoal,
  });
}

class YearInReviewArea {
  final String name;
  final int munrosClimbedThisYear;
  final int newMunrosThisYear;
  final int munrosClimbedTotal;
  final int areaTotal;

  YearInReviewArea({
    required this.name,
    required this.munrosClimbedThisYear,
    required this.newMunrosThisYear,
    required this.munrosClimbedTotal,
    required this.areaTotal,
  });

  int get munrosClimbedBefore => munrosClimbedTotal - newMunrosThisYear;
  bool get completedThisYear => newMunrosThisYear > 0 && munrosClimbedTotal >= areaTotal;
}

class YearInReviewDay {
  final DateTime date;
  final List<Munro> munrosClimbed;

  YearInReviewDay({
    required this.date,
    required this.munrosClimbed,
  });
}

class YearInReviewCommunity {
  final int totalMunrosClimbed;
  final int? percentile;
  final int climberCount;
  final int? mostClimbedMunroId;

  YearInReviewCommunity({
    required this.totalMunrosClimbed,
    required this.percentile,
    required this.climberCount,
    required this.mostClimbedMunroId,
  });

  static YearInReviewCommunity fromJSON(Map<String, dynamic> json) {
    return YearInReviewCommunity(
      totalMunrosClimbed: (json[YearInReviewCommunityFields.totalMunrosClimbed] as num).toInt(),
      percentile: json[YearInReviewCommunityFields.percentile] as int?,
      climberCount: (json[YearInReviewCommunityFields.climberCount] as num?)?.toInt() ?? 0,
      mostClimbedMunroId: json[YearInReviewCommunityFields.mostClimbedMunroId] as int?,
    );
  }
}

class YearInReviewCommunityFields {
  static const String totalMunrosClimbed = 'total_munros_climbed';
  static const String percentile = 'percentile';
  static const String climberCount = 'climber_count';
  static const String mostClimbedMunroId = 'most_climbed_munro_id';
}
