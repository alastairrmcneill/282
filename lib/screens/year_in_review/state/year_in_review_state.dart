import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class YearInReviewState extends ChangeNotifier {
  final YearInReviewRepository _yearInReviewRepository;
  final MunroCompletionState _munroCompletionsState;
  final MunroState _munroState;
  final AchievementsState _achievementState;

  final Analytics _analytics;
  final Logger _logger;

  YearInReviewState(
    this._yearInReviewRepository,
    this._munroCompletionsState,
    this._munroState,
    this._achievementState,
    this._analytics,
    this._logger,
  );

  YearInReviewStatus _status = YearInReviewStatus.initial;
  Error _error = Error();
  YearInReview? _yearInReview;

  YearInReviewStatus get status => _status;
  Error get error => _error;
  YearInReview? get yearInReview => _yearInReview;

  Future<void> load(int year) async {
    _status = YearInReviewStatus.loading;
    notifyListeners();

    try {
      List<Munro> allMunros = _munroState.munroList;
      List<Completion> myAllTimeCompletions = _munroCompletionsState.munroCompletions
          .map(
            (mc) => Completion(
              munroCompletion: mc,
              munro: allMunros.firstWhere((munro) => munro.id == mc.munroId),
            ),
          )
          .toList();

      List<Completion> completionsThisYear = myAllTimeCompletions
          .where((m) => m.munroCompletion.dateTimeCompleted.year == year)
          .toList()
        ..sort((a, b) => a.munroCompletion.dateTimeCompleted.compareTo(b.munroCompletion.dateTimeCompleted));

      List<Completion> completionsPreviousYears =
          myAllTimeCompletions.where((m) => m.munroCompletion.dateTimeCompleted.year != year).toList();

      List<Munro> uniqueMunrosClimbedThisYear = completionsThisYear.map((mc) => mc.munro).toSet().toList();
      List<Munro> uniqueMunrosClimbedTotal = myAllTimeCompletions.map((mc) => mc.munro).toSet().toList();

      _analytics.track(
        AnalyticsEvent.yearInReviewLoad,
        props: {
          AnalyticsProp.year: year,
          AnalyticsProp.munrosClimbedThisYear: completionsThisYear.length,
        },
      );

      List<Completion> newMunrosThisYear =
          completionsThisYear.where((m) => !completionsPreviousYears.any((p) => p.munro.id == m.munro.id)).toList();

      int totalHeightMeters = completionsThisYear.fold(0, (sum, m) => sum + (m.munro.meters));
      int totalHeightFeet = (totalHeightMeters * 3.28084).toInt();

      int daysInTheHills = completionsThisYear.map((m) => m.munroCompletion.dateTimeCompleted).toSet().length;

      Duration timeOnTheHill = completionsThisYear.fold(
          Duration.zero, (sum, m) => sum + (m.munroCompletion.completionDuration ?? Duration.zero));

      List<int> monthlyMunros = List.generate(12, (index) {
        return completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted.month == index + 1).length;
      });

      List<Munro> munrosByHeight = allMunros
          .where((munro) => completionsThisYear.any((m) => m.munro.id == munro.id))
          .toList()
        ..sort((a, b) => b.meters.compareTo(a.meters));

      DateTime firstDayDate = completionsThisYear.first.munroCompletion.dateTimeCompleted;
      List<Completion> munrosOnFirstDay =
          completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted == firstDayDate).toList();

      DateTime lastDayDate = completionsThisYear.last.munroCompletion.dateTimeCompleted;
      List<Completion> munrosOnLastDay =
          completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted == lastDayDate).toList();

      YearInReviewDay firstDayInTheHills = YearInReviewDay(
        date: firstDayDate,
        munrosClimbed: munrosOnFirstDay.map((c) => c.munro).toList(),
      );
      YearInReviewDay lastDayInTheHills = YearInReviewDay(
        date: lastDayDate,
        munrosClimbed: munrosOnLastDay.map((c) => c.munro).toList(),
      );

      DateTime? biggestDayDate = completionsThisYear.map((m) => m.munroCompletion.dateTimeCompleted).toSet().reduce(
          (a, b) => completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted == a).length >
                  completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted == b).length
              ? a
              : b);

      List<Completion> completionsOnBiggestDay =
          completionsThisYear.where((m) => m.munroCompletion.dateTimeCompleted == biggestDayDate).toList();

      YearInReviewDay biggestDayInTheHills = YearInReviewDay(
        date: biggestDayDate,
        munrosClimbed: completionsOnBiggestDay.map((c) => c.munro).toList(),
      );

      YearInReviewCommunity communityStats = await _loadCommunityStats(year);

      List<String> areaNames = allMunros.map((munro) => munro.area).toSet().toList();
      List<YearInReviewArea> areas = [];
      for (String area in areaNames) {
        List<Munro> munrosInArea = allMunros.where((munro) => munro.area == area).toList();
        List<Munro> munrosCompletedInAreaThisYear =
            uniqueMunrosClimbedThisYear.where((munro) => munrosInArea.any((m) => m.id == munro.id)).toList();
        List<Munro> munrosCompletedTotalInArea =
            uniqueMunrosClimbedTotal.where((munro) => munrosInArea.any((m) => m.id == munro.id)).toList();

        if (munrosCompletedInAreaThisYear.isEmpty) continue;
        areas.add(
          YearInReviewArea(
            name: area,
            areaTotal: munrosInArea.length,
            munrosClimbedThisYear: munrosCompletedInAreaThisYear.length,
            newMunrosThisYear: munrosCompletedInAreaThisYear
                .where((munro) => !completionsPreviousYears.any((p) => p.munro.id == munro.id))
                .length,
            munrosClimbedTotal: munrosCompletedTotalInArea.length,
          ),
        );
      }

      areas.sort((a, b) => b.munrosClimbedTotal.compareTo(a.munrosClimbedTotal));

      List<int> milestones = _achievementState.achievements
          .where((a) => a.type == AchievementTypes.totalCount)
          .map((a) => a.criteriaCount ?? 0)
          .toList();

      milestones.sort((a, b) => b.compareTo(a));

      List<int> milestonesReached = milestones
          .where((m) =>
              m <= uniqueMunrosClimbedTotal.length &&
              m > (uniqueMunrosClimbedTotal.length - uniqueMunrosClimbedThisYear.length))
          .toList();

      final int? annualGoal = _achievementState.achievements
          .where((a) => a.type == AchievementTypes.annualGoal)
          .where((a) => a.criteriaValue == year.toString())
          .map((a) => a.annualTarget)
          .first;

      _yearInReview = YearInReview(
        year: year,
        munrosClimbedThisYear: completionsThisYear.length,
        munrosClimbedTotal: _munroCompletionsState.munroCompletions.length,
        uniqueMunrosClimbedThisYear: uniqueMunrosClimbedThisYear.length,
        uniqueMunrosClimbedTotal: uniqueMunrosClimbedTotal.length,
        newMunrosThisYear: newMunrosThisYear.length,
        totalHeightMeters: totalHeightMeters,
        totalHeightFeet: totalHeightFeet,
        daysInTheHills: daysInTheHills,
        timeOnTheHill: timeOnTheHill,
        monthlyMunros: monthlyMunros,
        highestMunroThisYear: munrosByHeight.first,
        lowestMunroThisYear: munrosByHeight.last,
        firstDayInTheHills: firstDayInTheHills,
        lastDayInTheHills: lastDayInTheHills,
        biggestDayInTheHills: biggestDayInTheHills,
        community: communityStats,
        communityMostClimbedMunro: allMunros.where((m) => m.id == communityStats.mostClimbedMunroId).firstOrNull,
        areas: areas,
        milestonesReached: milestonesReached,
        annualGoal: annualGoal,
      );

      _status = YearInReviewStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _status = YearInReviewStatus.error;
      _error = Error(
        code: error.toString(),
        message: 'Error loading year in review',
      );
      _logger.error(
        'Error loading year in review',
        error: error,
        stackTrace: stackTrace,
      );
      notifyListeners();
    }
  }

  Future<YearInReviewCommunity> _loadCommunityStats(int year) async {
    try {
      final stats = await _yearInReviewRepository.getCommunityStats(year);
      if (stats != null) return stats;
    } catch (error, stackTrace) {
      _logger.error('Error loading year in review community stats', error: error, stackTrace: stackTrace);
    }
    return YearInReviewCommunity(totalMunrosClimbed: 0, percentile: null, climberCount: 0, mostClimbedMunroId: null);
  }

  set setStatus(YearInReviewStatus searchStatus) {
    _status = searchStatus;
    notifyListeners();
  }

  set setError(Error error) {
    _status = YearInReviewStatus.error;
    _error = error;
    notifyListeners();
  }

  void reset() {
    _status = YearInReviewStatus.initial;
    _error = Error();
    notifyListeners();
  }
}

enum YearInReviewStatus { initial, loading, loaded, error }

class Completion {
  final MunroCompletion munroCompletion;
  final Munro munro;

  Completion({
    required this.munroCompletion,
    required this.munro,
  });
}
