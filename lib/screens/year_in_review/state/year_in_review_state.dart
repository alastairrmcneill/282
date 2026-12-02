import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';

class YearInReviewState extends ChangeNotifier {
  final YearInReviewRepository _yearInReviewRepository;
  final UserAchievementsRepository _userAchievementsRepository;
  final UserState _userState;
  final MunroCompletionState _munroCompletionState;
  final MunroState _munroState;
  final Analytics _analytics;
  final Logger _logger;

  YearInReviewState(
    this._yearInReviewRepository,
    this._userAchievementsRepository,
    this._userState,
    this._munroCompletionState,
    this._munroState,
    this._analytics,
    this._logger,
  );

  YearInReviewStatus _status = YearInReviewStatus.initial;
  Error _error = Error();
  YearInReview? _review;
  YearInReviewCommunity? _community;
  int _currentSlideIndex = 0;
  final Set<YearInReviewSlide> _viewedSlides = {};

  YearInReviewStatus get status => _status;
  Error get error => _error;
  YearInReview? get review => _review;
  YearInReviewCommunity? get community => _community;
  int get currentSlideIndex => _currentSlideIndex;

  Munro? get communityTopMunro {
    final id = _community?.communityTopMunroId;
    if (id == null) return null;
    return _munroState.munroList.where((m) => m.id == id).firstOrNull;
  }

  List<YearInReviewSlide> get slides {
    final review = _review;
    if (review == null) return [];
    if (review.isEmpty) return [YearInReviewSlide.empty];

    return [
      YearInReviewSlide.intro,
      YearInReviewSlide.summits,
      YearInReviewSlide.height,
      YearInReviewSlide.months,
      YearInReviewSlide.areas,
      YearInReviewSlide.highlights,
      if (review.hasChallenge) YearInReviewSlide.challenge,
      if (_community?.hasSocialActivity ?? false) YearInReviewSlide.social,
      if (_community != null && _community!.communityClimbers > 0) YearInReviewSlide.community,
      YearInReviewSlide.summary,
    ];
  }

  Future<void> load({required int year}) async {
    final userId = _userState.currentUser?.uid;
    if (userId == null) {
      setError = Error(message: 'You must be logged in to see your Year in Review.');
      return;
    }

    setStatus = YearInReviewStatus.loading;

    try {
      if (_munroState.munroList.isEmpty) await _munroState.loadMunros();
      if (_munroCompletionState.status != MunroCompletionsStatus.loaded) {
        await _munroCompletionState.loadUserMunroCompletions();
      }

      final results = await Future.wait([
        _loadAchievements(userId),
        _loadCommunity(year),
      ]);

      _review = YearInReviewCalculator.calculate(
        year: year,
        completions: _munroCompletionState.munroCompletions,
        munros: _munroState.munroList,
        achievements: results[0] as List<Achievement>,
      );
      _community = results[1] as YearInReviewCommunity?;
      _currentSlideIndex = 0;
      _viewedSlides.clear();
      _status = YearInReviewStatus.loaded;
      notifyListeners();

      _analytics.track(AnalyticsEvent.yearInReviewOpened, props: {
        AnalyticsProp.year: year,
        AnalyticsProp.munrosLogged: _review!.totalSummits,
      });
      _trackSlideViewed();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(
        code: error.toString(),
        message: 'There was an issue loading your Year in Review. Please try again.',
      );
    }
  }

  Future<List<Achievement>> _loadAchievements(String userId) async {
    try {
      return await _userAchievementsRepository.getUserAchievements(userId: userId);
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      return [];
    }
  }

  static const Duration communityTimeout = Duration(seconds: 4);

  // Social + community stats are a bonus; the review still works without them,
  // so a slow RPC never holds up the personal slides for long.
  Future<YearInReviewCommunity?> _loadCommunity(int year) async {
    try {
      return await _yearInReviewRepository.getCommunityStats(year: year).timeout(communityTimeout);
    } on TimeoutException {
      _logger.info('Year in Review community stats timed out after ${communityTimeout.inSeconds}s');
      return null;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      return null;
    }
  }

  set setCurrentSlideIndex(int index) {
    if (index < 0 || index >= slides.length || index == _currentSlideIndex) return;
    _currentSlideIndex = index;
    notifyListeners();
    _trackSlideViewed();
  }

  void _trackSlideViewed() {
    if (slides.isEmpty) return;
    final slide = slides[_currentSlideIndex];
    if (!_viewedSlides.add(slide)) return;
    _analytics.track(AnalyticsEvent.yearInReviewSlideViewed, props: {
      AnalyticsProp.year: _review?.year,
      AnalyticsProp.slideName: slide.name,
      AnalyticsProp.slideIndex: _currentSlideIndex,
    });
  }

  void trackShared() {
    _analytics.track(AnalyticsEvent.yearInReviewShared, props: {
      AnalyticsProp.year: _review?.year,
      AnalyticsProp.munrosLogged: _review?.totalSummits,
    });
  }

  set setStatus(YearInReviewStatus status) {
    _status = status;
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
    _review = null;
    _community = null;
    _currentSlideIndex = 0;
    _viewedSlides.clear();
    notifyListeners();
  }
}

enum YearInReviewStatus { initial, loading, loaded, error }

enum YearInReviewSlide {
  empty,
  intro,
  summits,
  height,
  months,
  areas,
  highlights,
  challenge,
  social,
  community,
  summary
}
