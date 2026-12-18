import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class LikesState extends ChangeNotifier {
  final LikesRepository _repository;
  final UserState _userState;
  final Logger _logger;
  LikesState(this._repository, this._userState, this._logger);

  LikesStatus _status = LikesStatus.initial;
  Error _error = Error();
  String? _postId;
  List<Like> _likes = [];
  bool _hasReachedEnd = false;

  LikesStatus get status => _status;
  Error get error => _error;
  String get postId => _postId!;
  List<Like> get likes => _likes;

  Future<void> getPostLikes({required String postId, bool isRefresh = false}) async {
    _hasReachedEnd = false;
    _postId = postId;
    try {
      if (!isRefresh) _status = LikesStatus.loading;
      notifyListeners();

      List<String> excludedUserIds = _userState.blockedUsers;

      _likes = await _repository.readPostLikes(
        postId: _postId!,
        excludedUserIds: excludedUserIds,
      );

      _status = LikesStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      if (isRefresh) return;
      setError = Error(message: "There was an error loading likes.");
      notifyListeners();
    }
  }

  Future<void> paginatePostLikes() async {
    try {
      if (_hasReachedEnd) return;
      _status = LikesStatus.paginating;
      notifyListeners();
      List<String> excludedUserIds = _userState.blockedUsers;

      List<Like> newLikes = await _repository.readPostLikes(
        postId: _postId!,
        excludedUserIds: excludedUserIds,
        offset: _likes.length,
      );

      if (newLikes.isEmpty) {
        _hasReachedEnd = true;
      }
      _likes.addAll(newLikes);
      _status = LikesStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an error loading more likes.");
      notifyListeners();
    }
  }

  set setError(Error error) {
    _status = LikesStatus.error;
    _error = error;
    notifyListeners();
  }

  set setPostId(String postId) {
    _postId = postId;
    notifyListeners();
  }

  void reset() {
    _status = LikesStatus.initial;
    _error = Error();
    _postId = null;
    _likes = [];
    _hasReachedEnd = false;
    notifyListeners();
  }
}

enum LikesStatus { initial, loading, loaded, paginating, error }
