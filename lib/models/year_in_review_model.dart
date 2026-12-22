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

  Map<String, dynamic> toJson() {
    return {
      YearInReviewFields.year: year,
      YearInReviewFields.munrosClimbedThisYear: munrosClimbedThisYear,
      YearInReviewFields.munrosClimbedTotal: munrosClimbedTotal,
      YearInReviewFields.uniqueMunrosClimbedThisYear: uniqueMunrosClimbedThisYear,
      YearInReviewFields.uniqueMunrosClimbedTotal: uniqueMunrosClimbedTotal,
      YearInReviewFields.newMunrosThisYear: newMunrosThisYear,
      YearInReviewFields.totalHeightMeters: totalHeightMeters,
      YearInReviewFields.totalHeightFeet: totalHeightFeet,
      YearInReviewFields.daysInTheHills: daysInTheHills,
      YearInReviewFields.timeOnTheHill: timeOnTheHill.inSeconds,
      YearInReviewFields.monthlyMunros: monthlyMunros,
      YearInReviewFields.highestMunroThisYear: highestMunroThisYear.id,
      YearInReviewFields.lowestMunroThisYear: lowestMunroThisYear.id,
      YearInReviewFields.firstDayInTheHills: firstDayInTheHills.toJson(),
      YearInReviewFields.lastDayInTheHills: lastDayInTheHills?.toJson(),
      YearInReviewFields.biggestDayInTheHills: biggestDayInTheHills?.toJson(),
      YearInReviewFields.community: community.toJson(),
      YearInReviewFields.communityMostClimbedMunro: communityMostClimbedMunro?.id,
      YearInReviewFields.areas: areas.map((area) => area.toJson()).toList(),
      YearInReviewFields.milestonesReached: milestonesReached,
      YearInReviewFields.annualGoal: annualGoal,
    };
  }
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

  Map<String, dynamic> toJson() {
    return {
      YearInReviewAreaFields.name: name,
      YearInReviewAreaFields.munrosClimbedThisYear: munrosClimbedThisYear,
      YearInReviewAreaFields.newMunrosThisYear: newMunrosThisYear,
      YearInReviewAreaFields.munrosClimbedTotal: munrosClimbedTotal,
      YearInReviewAreaFields.areaTotal: areaTotal,
    };
  }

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

  Map<String, dynamic> toJson() {
    return {
      YearInReviewDayFields.date: date.toIso8601String(),
      YearInReviewDayFields.munrosClimbed: munrosClimbed.map((munro) => munro.id).toList(),
    };
  }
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

  Map<String, dynamic> toJson() {
    return {
      YearInReviewCommunityFields.totalMunrosClimbed: totalMunrosClimbed,
      YearInReviewCommunityFields.percentile: percentile,
      YearInReviewCommunityFields.climberCount: climberCount,
      YearInReviewCommunityFields.mostClimbedMunroId: mostClimbedMunroId,
    };
  }
}

class YearInReviewFields {
  static const String year = 'year';
  static const String munrosClimbedThisYear = 'munrosClimbedThisYear';
  static const String munrosClimbedTotal = 'munrosClimbedTotal';
  static const String uniqueMunrosClimbedThisYear = 'uniqueMunrosClimbedThisYear';
  static const String uniqueMunrosClimbedTotal = 'uniqueMunrosClimbedTotal';
  static const String newMunrosThisYear = 'newMunrosThisYear';
  static const String totalHeightMeters = 'totalHeightMeters';
  static const String totalHeightFeet = 'totalHeightFeet';
  static const String daysInTheHills = 'daysInTheHills';
  static const String timeOnTheHill = 'timeOnTheHill';
  static const String monthlyMunros = 'monthlyMunros';
  static const String highestMunroThisYear = 'highestMunroThisYear';
  static const String lowestMunroThisYear = 'lowestMunroThisYear';
  static const String firstDayInTheHills = 'firstDayInTheHills';
  static const String lastDayInTheHills = 'lastDayInTheHills';
  static const String biggestDayInTheHills = 'biggestDayInTheHills';
  static const String community = 'community';
  static const String communityMostClimbedMunro = 'communityMostClimbedMunro';
  static const String areas = 'areas';
  static const String milestonesReached = 'milestonesReached';
  static const String annualGoal = 'annualGoal';
}

class YearInReviewAreaFields {
  static const String name = 'name';
  static const String munrosClimbedThisYear = 'munrosClimbedThisYear';
  static const String newMunrosThisYear = 'newMunrosThisYear';
  static const String munrosClimbedTotal = 'munrosClimbedTotal';
  static const String areaTotal = 'areaTotal';
}

class YearInReviewDayFields {
  static const String date = 'date';
  static const String munrosClimbed = 'munrosClimbed';
}

class YearInReviewCommunityFields {
  static const String totalMunrosClimbed = 'total_munros_climbed';
  static const String percentile = 'percentile';
  static const String climberCount = 'climber_count';
  static const String mostClimbedMunroId = 'most_climbed_munro_id';
}

enum YearInReviewSlide {
  intro,
  summits,
  height,
  months,
  areas,
  highlights,
  challenge,
  community,
  summary,
}
