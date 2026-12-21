import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class UserLikeState extends ChangeNotifier {
  final LikesRepository _repository;
  final UserState _userState;
  final Analytics _analytics;
  final Logger _logger;

  UserLikeState(
    this._repository,
    this._userState,
    this._analytics,
    this._logger,
  );

  UserLikeStatus _status = UserLikeStatus.initial;
  Error _error = Error();
  Set<String> _likedPosts = {};
  Set<String> _recentlyLikedPosts = {};
  Set<String> _recentlyUnlikedPosts = {};
  final Set<String> _pendingPosts = {};

  UserLikeStatus get status => _status;
  Error get error => _error;
  Set<String> get likedPosts => _likedPosts;
  Set<String> get recentlyLikedPosts => _recentlyLikedPosts;
  Set<String> get recentlyUnlikedPosts => _recentlyUnlikedPosts;

  Future<void> likePost({
    required Post post,
    required void Function(Post newPost) onPostUpdated,
  }) async {
    if (_pendingPosts.contains(post.uid)) {
      return;
    }
    _pendingPosts.add(post.uid);
    Like like = Like(
      postId: post.uid,
      userId: _userState.currentUser?.uid ?? "",
      userDisplayName: _userState.currentUser?.displayName ?? "User",
      userProfilePictureURL: _userState.currentUser?.profilePictureURL,
      dateTimeCreated: DateTime.now(),
    );

    if (_recentlyUnlikedPosts.contains(post.uid)) {
      _recentlyUnlikedPosts.remove(post.uid);
    } else {
      _recentlyLikedPosts.add(post.uid);
    }
    _likedPosts.add(post.uid);

    Post newPost = post.copyWith(likes: post.likes + 1);
    onPostUpdated(newPost);

    notifyListeners();

    try {
      await _repository.create(like: like);
      _analytics.track(
        AnalyticsEvent.likePost,
        props: {
          AnalyticsProp.postId: post.uid,
        },
      );
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);

      _likedPosts.remove(post.uid);
      if (_recentlyLikedPosts.contains(post.uid)) {
        _recentlyLikedPosts.remove(post.uid);
      } else {
        _recentlyUnlikedPosts.add(post.uid);
      }

      onPostUpdated(post);
      notifyListeners();
    } finally {
      _pendingPosts.remove(post.uid);
    }
  }

  Future<void> unLikePost({
    required Post post,
    required void Function(Post newPost) onPostUpdated,
  }) async {
    if (_pendingPosts.contains(post.uid)) {
      return;
    }
    _pendingPosts.add(post.uid);
    _likedPosts.remove(post.uid);
    if (_recentlyLikedPosts.contains(post.uid)) {
      _recentlyLikedPosts.remove(post.uid);
    } else {
      _recentlyUnlikedPosts.add(post.uid);
    }

    Post newPost = post.copyWith(likes: post.likes - 1);
    onPostUpdated(newPost);
    notifyListeners();

    try {
      await _repository.delete(
        postId: post.uid,
        userId: _userState.currentUser?.uid ?? "",
      );
      _analytics.track(
        AnalyticsEvent.unlikePost,
        props: {
          AnalyticsProp.postId: post.uid,
        },
      );
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      if (_recentlyUnlikedPosts.contains(post.uid)) {
        _recentlyUnlikedPosts.remove(post.uid);
      } else {
        _recentlyLikedPosts.add(post.uid);
      }
      onPostUpdated(post);

      _likedPosts.add(post.uid);
      notifyListeners();
    } finally {
      _pendingPosts.remove(post.uid);
    }
  }

  Future<void> getLikedPostIds({required List<Post> posts}) async {
    _status = UserLikeStatus.loading;
    notifyListeners();
    try {
      final likedPosts = await _repository.getLikedPostIds(
        userId: _userState.currentUser?.uid ?? "",
        posts: posts,
      );

      _likedPosts.addAll(likedPosts);
      _status = UserLikeStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an error loading liked posts.");
    }
  }

  set setError(Error error) {
    _status = UserLikeStatus.error;
    _error = error;
    notifyListeners();
  }

  void reset() {
    _recentlyLikedPosts = {};
    _likedPosts = {};
    _recentlyUnlikedPosts = {};
    _status = UserLikeStatus.initial;
    _error = Error();
    notifyListeners();
  }
}

enum UserLikeStatus { initial, loading, loaded, error }
