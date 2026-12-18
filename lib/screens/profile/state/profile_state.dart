import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class ProfileState extends ChangeNotifier {
  final ProfileRepository _profileRepository;
  final MunroPicturesRepository _munroPicturesRepository;
  final PostsRepository _postsRepository;
  final UserState _userState;
  final UserLikeState _userLikeState;
  final MunroCompletionsRepository _munroCompletionsRepository;
  final Logger _logger;

  ProfileState(
    this._profileRepository,
    this._munroPicturesRepository,
    this._postsRepository,
    this._userState,
    this._userLikeState,
    this._munroCompletionsRepository,
    this._logger,
  );

  ProfileStatus _status = ProfileStatus.initial;
  ProfilePhotoStatus _photoStatus = ProfilePhotoStatus.initial;
  Profile? _profile;
  bool _isCurrentUser = false;
  List<Post> _posts = [];
  List<MunroPicture> _profilePhotos = [];
  List<MunroCompletion> _munroCompletions = [];
  Error _error = Error();
  bool _postsHasReachedEnd = false;

  Profile? get profile => _profile;
  ProfileStatus get status => _status;
  ProfilePhotoStatus get photoStatus => _photoStatus;
  bool get isCurrentUser => _isCurrentUser;
  List<Post> get posts => _posts;
  List<MunroPicture> get profilePhotos => _profilePhotos;
  List<MunroCompletion> get munroCompletions => _munroCompletions;
  Error get error => _error;

  Future<void> loadProfileFromUserId({required String userId, bool isRefresh = false}) async {
    _postsHasReachedEnd = false;
    if (!isRefresh) {
      _status = ProfileStatus.loading;
      notifyListeners();
    }

    try {
      _profile = await _profileRepository.getProfileFromUserId(userId: userId);

      _isCurrentUser = _userState.currentUser?.uid == userId;

      await getProfilePosts(isRefresh: isRefresh);

      getMunroPictures(profileId: userId);

      // Set loading status?
      setStatus = ProfileStatus.loaded;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      if (isRefresh) return;
      setError = Error(
        code: error.toString(),
        message: "There was an issue loading the profile. Please try again.",
      );
    }
  }

  Future<void> getProfileMunroCompletions() async {
    try {
      final munroCompletions = await _munroCompletionsRepository.getUserMunroCompletions(
        userId: _profile?.id ?? "",
      );
      _munroCompletions = munroCompletions;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(
        code: error.toString(),
        message: "There was an issue loading the munros. Please try again.",
      );
    }
  }

  Future<void> getMunroPictures({required String profileId}) async {
    try {
      _photoStatus = ProfilePhotoStatus.loading;
      notifyListeners();
      final blockedUsers = _userState.blockedUsers;
      List<MunroPicture> pictures = await _munroPicturesRepository.readProfilePictures(
        profileId: profileId,
        excludedAuthorIds: blockedUsers,
        offset: 0,
        count: 4,
      );

      _profilePhotos = pictures;

      _photoStatus = ProfilePhotoStatus.loaded;
      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an issue loading pictures for this profile. Please try again.");
    }
  }

  Future<void> getProfilePosts({bool isRefresh = false}) async {
    try {
      if (!isRefresh) setStatus = ProfileStatus.loading;
      // Get posts
      final posts = await _postsRepository.readPostsFromUserId(
        userId: _profile?.id ?? "",
      );

      // Check likes
      _userLikeState.reset();
      _userLikeState.getLikedPostIds(posts: posts);

      _posts = posts;
      setStatus = ProfileStatus.loaded;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      if (isRefresh) return;
      setError = Error(message: "There was an retreiving your posts. Please try again.");
    }
  }

  Future<void> paginateProfilePosts() async {
    if (_postsHasReachedEnd) return;
    try {
      setStatus = ProfileStatus.paginating;

      // Add posts from database (keyset cursor = last post currently shown)
      List<Post> newPosts = await _postsRepository.readPostsFromUserId(
        userId: _profile?.id ?? "",
        lastPost: _posts.isEmpty ? null : _posts.last,
      );

      // Check likes
      _userLikeState.getLikedPostIds(posts: newPosts);

      // Set state
      if (newPosts.isEmpty) {
        _postsHasReachedEnd = true;
      }
      _posts.addAll(newPosts);
      setStatus = ProfileStatus.loaded;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(message: "There was an issue loading your posts. Please try again.");
    }
  }

  set setStatus(ProfileStatus profileStatus) {
    _status = profileStatus;
    notifyListeners();
  }

  void removePost(Post post) {
    if (_posts.contains(post)) {
      _posts.remove(post);
    }
    notifyListeners();
  }

  void updatePost(Post post) {
    int index = _posts.indexWhere((element) => element.uid == post.uid);
    if (index != -1) {
      _posts[index] = post;
    }
    notifyListeners();
  }

  void adjustFollowersCount(int delta) {
    if (_profile == null) return;
    _profile = _profile!.copyWith(followersCount: (_profile!.followersCount ?? 0) + delta);
    notifyListeners();
  }

  set setError(Error error) {
    _status = ProfileStatus.error;
    _error = error;
    notifyListeners();
  }
}

enum ProfileStatus { initial, loading, loaded, paginating, error }

enum ProfilePhotoStatus { initial, loading, loaded, paginating, error }
