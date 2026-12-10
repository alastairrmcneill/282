import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';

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
  ) {
    _munroCompletionsState.addListener(_onCompletionsChanged);
  }

  YearInReviewStatus _status = YearInReviewStatus.initial;
  Error _error = Error();
  YearInReview? _yearInReview;
  int _year = 0;

  YearInReviewStatus get status => _status;
  Error get error => _error;
  YearInReview? get yearInReview => _yearInReview;
  int get year => _year;

  Future<void> load(int year) async {
    _year = year;
    _status = YearInReviewStatus.loading;
    notifyListeners();

    try {
      if (!_hasClimbsIn(year)) {
        _status = YearInReviewStatus.empty;
        notifyListeners();
        return;
      }

      final community = await _loadCommunityStats(year);

      _yearInReview = YearInReviewCalculator.build(
        year: year,
        allMunros: _munroState.munroList,
        completions: _munroCompletionsState.munroCompletions,
        achievements: _achievementState.achievements,
        community: community,
      );

      _analytics.track(
        AnalyticsEvent.yearInReviewLoad,
        props: {
          AnalyticsProp.year: year,
          AnalyticsProp.munrosClimbedThisYear: _yearInReview!.munrosClimbedThisYear,
        },
      );

      _status = YearInReviewStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error('Error loading year in review', error: error, stackTrace: stackTrace);
      setError = Error(code: error.toString(), message: 'Error loading year in review');
    }
  }

  bool _hasClimbsIn(int year) {
    final climbs = YearInReviewCalculator.toClimbs(_munroCompletionsState.munroCompletions, _munroState.munroList);
    return YearInReviewCalculator.climbsInYear(climbs, year).isNotEmpty;
  }

  // Fills in the review once the user logs a climb from the empty state
  void _onCompletionsChanged() {
    if (_status == YearInReviewStatus.empty && _hasClimbsIn(_year)) load(_year);
  }

  // Community stats are non-essential; a failure here shouldn't block the rest of the review.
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

  @override
  void dispose() {
    _munroCompletionsState.removeListener(_onCompletionsChanged);
    super.dispose();
  }
}

enum YearInReviewStatus { initial, loading, loaded, empty, error }
