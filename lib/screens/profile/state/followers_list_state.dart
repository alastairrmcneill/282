import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class FollowersListState extends ChangeNotifier {
  final FollowersRepository _repository;
  final UserState _userState;
  final Logger _logger;

  FollowersListState(
    this._repository,
    this._userState,
    this._logger,
  );

  FollowersListStatus _status = FollowersListStatus.initial;
  List<FollowingRelationship> _followers = [];
  List<FollowingRelationship> _following = [];
  Error _error = Error();
  bool _followersHasReachedEnd = false;
  bool _followingHasReachedEnd = false;

  FollowersListStatus get status => _status;
  List<FollowingRelationship> get followers => _followers;
  List<FollowingRelationship> get following => _following;
  Error get error => _error;

  Future<void> loadInitialFollowersAndFollowing({required String userId}) async {
    UserState userState = _userState;
    _followersHasReachedEnd = false;
    _followingHasReachedEnd = false;

    List<String> blockedUsers = userState.blockedUsers;

    try {
      _status = FollowersListStatus.loading;
      notifyListeners();

      // Load followers from database
      _followers = await _repository.getFollowersFromUid(
        targetId: userId,
        excludedUserIds: blockedUsers,
      );

      // Load following from database
      _following = await _repository.getFollowingFromUid(
        sourceId: userId,
        excludedUserIds: blockedUsers,
      );

      _status = FollowersListStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an issue. Please try again.");
    }
  }

  Future<void> paginateFollowers({required String userId}) async {
    UserState userState = _userState;

    List<String> blockedUsers = userState.blockedUsers;

    try {
      if (_followersHasReachedEnd) return;
      _status = FollowersListStatus.paginating;
      notifyListeners();

      // Add followers from database
      List<FollowingRelationship> newFollowers = await _repository.getFollowersFromUid(
        targetId: userId,
        excludedUserIds: blockedUsers,
        offset: _followers.length,
      );

      if (newFollowers.isEmpty) {
        _followersHasReachedEnd = true;
      }
      _followers.addAll(newFollowers);

      _status = FollowersListStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an issue. Please try again.");
    }
  }

  Future<void> paginateFollowing({required String userId}) async {
    UserState userState = _userState;

    List<String> blockedUsers = userState.blockedUsers;

    try {
      if (_followingHasReachedEnd) return;
      _status = FollowersListStatus.paginating;
      notifyListeners();

      // Add following from database
      List<FollowingRelationship> newFollowing = await _repository.getFollowingFromUid(
        sourceId: userId,
        excludedUserIds: blockedUsers,
        offset: _following.length,
      );

      if (newFollowing.isEmpty) {
        _followingHasReachedEnd = true;
      }
      _following.addAll(newFollowing);

      _status = FollowersListStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an issue. Please try again.");
    }
  }

  set setStatus(FollowersListStatus followersListStatus) {
    _status = followersListStatus;
    notifyListeners();
  }

  set setFollowers(List<FollowingRelationship> followers) {
    _followers = followers;
    notifyListeners();
  }

  set addFollowers(List<FollowingRelationship> followers) {
    _followers.addAll(followers);
    notifyListeners();
  }

  set setFollowing(List<FollowingRelationship> following) {
    _following = following;
    notifyListeners();
  }

  set addFollowing(List<FollowingRelationship> following) {
    _following.addAll(following);
    notifyListeners();
  }

  void clear() {
    _followers = [];
    _following = [];
  }

  set setError(Error error) {
    _status = FollowersListStatus.error;
    _error = error;
    notifyListeners();
  }

  void reset() {
    _status = FollowersListStatus.initial;
    _error = Error();
    _followers = [];
    _following = [];
    _followersHasReachedEnd = false;
    _followingHasReachedEnd = false;
    clear();
  }
}

enum FollowersListStatus { initial, loading, loaded, paginating, followLoading, followLoaded, error }
