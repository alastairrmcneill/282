import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class StravaActivityReviewState extends ChangeNotifier {
  final MunroMatchesRepository _munroMatchesRepository;
  final UserState _userState;
  final Logger _logger;

  StravaActivityReviewState(
    this._munroMatchesRepository,
    this._userState,
    this._logger,
  );

  List<PendingActivityReview> _pendingReviews = [];
  Set<String> _selectedMatchIds = {};

  List<PendingActivityReview> get pendingReviews => _pendingReviews;
  Set<String> get selectedMatchIds => _selectedMatchIds;

  Future<List<PendingActivityReview>> loadPendingReviews() async {
    final userId = _userState.currentUser?.uid;
    if (userId == null) return [];

    try {
      _pendingReviews = await _munroMatchesRepository.getUsersPendingActivityReviews(userId: userId);
      notifyListeners();
      return _pendingReviews;
    } catch (error, stackTrace) {
      _logger.error('Failed to load pending matches', error: error, stackTrace: stackTrace);
      return [];
    }
  }

  void startReviewing(PendingActivityReview review) {
    _selectedMatchIds = review.matches.map((match) => match.id).toSet();
    notifyListeners();
  }

  void toggleMatchSelection(String matchId) {
    if (!_selectedMatchIds.remove(matchId)) _selectedMatchIds.add(matchId);
    notifyListeners();
  }

  Future<bool> finalizeReview({
    required PendingActivityReview review,
    required Set<String> confirmedMatchIds,
  }) {
    final matchIds = review.matches.map((m) => m.id).toSet();
    return _resolve(
      reviews: [review],
      confirmed: matchIds.intersection(confirmedMatchIds).toList(),
      rejected: matchIds.difference(confirmedMatchIds).toList(),
    );
  }

  Future<bool> rejectReviews({required List<PendingActivityReview> reviews}) {
    return _resolve(
      reviews: reviews,
      confirmed: [],
      rejected: reviews.expand((r) => r.matches.map((m) => m.id)).toList(),
    );
  }

  // Optimistic: the UI moves on immediately and the reviews come back if saving fails.
  Future<bool> _resolve({
    required List<PendingActivityReview> reviews,
    required List<String> confirmed,
    required List<String> rejected,
  }) async {
    _pendingReviews = _pendingReviews.where((r) => !reviews.contains(r)).toList();
    _selectedMatchIds = {};
    notifyListeners();

    try {
      await Future.wait([
        _munroMatchesRepository.updateMatchesStatus(matchIds: confirmed, status: MunroMatchStatus.confirmed),
        _munroMatchesRepository.updateMatchesStatus(matchIds: rejected, status: MunroMatchStatus.rejected),
      ]);
      return true;
    } catch (error, stackTrace) {
      _logger.error('Failed to save activity review', error: error, stackTrace: stackTrace);
      _pendingReviews = [..._pendingReviews, ...reviews];
      notifyListeners();
      return false;
    }
  }
}
