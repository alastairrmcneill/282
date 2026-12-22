import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics_base.dart';
import 'package:two_eight_two/helpers/helpers.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

const _maxConcurrentImageUploads = 3;

class CreatePostState extends ChangeNotifier {
  final PostsRepository _postsRepository;
  final MunroPicturesRepository _munroPicturesRepository;
  final StorageRepository _storageRepository;
  final UserState _userState;
  final MunroCompletionState _munroCompletionState;
  final Analytics _analytics;
  final Logger _logger;

  CreatePostState(
    this._postsRepository,
    this._munroPicturesRepository,
    this._storageRepository,
    this._userState,
    this._munroCompletionState,
    this._analytics,
    this._logger,
  );

  CreatePostStatus _status = CreatePostStatus.initial;
  Error _error = Error();
  String? _title;
  String? _description;
  DateTime? _completionDate;
  TimeOfDay? _completionStartTime;
  Duration? _completionDuration;
  Map<int, List<String>> _existingImages = {};
  Map<int, List<File>> _addedImages = {};
  Set<String> _deletedImages = {};
  Set<int> _existingMunroIds = {};
  Set<int> _addedMunroIds = {};
  Set<int> _deletedMunroIds = {};
  String? _postPrivacy;
  Post? _editingPost;
  bool _prefilledFromStrava = false;

  CreatePostStatus get status => _status;
  Error get error => _error;
  String? get title => _title;
  String? get description => _description;
  DateTime? get completionDate => _completionDate;
  TimeOfDay? get completionStartTime => _completionStartTime;
  Duration? get completionDuration => _completionDuration;
  Map<int, List<String>> get existingImages => _existingImages;
  Map<int, List<File>> get addedImages => _addedImages;
  Set<String> get deletedImages => _deletedImages;
  Set<int> get existingMunroIds => _existingMunroIds;
  Set<int> get addedMunroIds => _addedMunroIds;
  Set<int> get deletedMunroIds => _deletedMunroIds;
  Set<int> get selectedMunroIds => _existingMunroIds.union(_addedMunroIds);
  String? get postPrivacy => _postPrivacy;
  bool get hasImage =>
      _addedImages.values.any((element) => element.isNotEmpty) ||
      _existingImages.values.any((element) => element.isNotEmpty);
  Post? get editingPost => _editingPost;
  bool get prefilledFromStrava => _prefilledFromStrava;

  Future<Post?> createPost() async {
    final authorId = _userState.currentUser?.uid;
    if (authorId == null) {
      setError = Error(message: "You must be logged in to create a post.");
      return null;
    }
    try {
      setStatus = CreatePostStatus.loading;

      // Upload picture and get url
      Map<int, List<String>> addedImageUrlsMap = {};
      final imagesToUpload = <(int, File)>[];

      for (int munroId in _addedImages.keys) {
        for (File image in _addedImages[munroId]!) {
          imagesToUpload.add((munroId, image));
        }
      }

      final List<(int, String)> results;
      try {
        results = await mapWithConcurrency(imagesToUpload, _maxConcurrentImageUploads, (entry) async {
          final (munroId, image) = entry;
          final imageURL = await _storageRepository.uploadImage(imageFile: image, type: ImageUploadType.post);
          return (munroId, imageURL);
        });
      } catch (error) {
        _analytics.track(
          AnalyticsEvent.photoUploadFailed,
          props: {
            AnalyticsProp.source: AnalyticsEvent.createPost,
            AnalyticsProp.imagesAdded: imagesToUpload.length,
          },
        );
        rethrow;
      }

      for (final (munroId, imageURL) in results) {
        if (addedImageUrlsMap[munroId] == null) {
          addedImageUrlsMap[munroId] = [];
        }
        addedImageUrlsMap[munroId]!.add(imageURL);
      }

      // Get title
      String title = "";
      if (_title == null) {
        DateTime now = DateTime.now();
        if (now.month == 1 || now.month == 2 || now.month == 12) {
          title = "Winter Hike";
        } else if (now.month >= 3 && now.month <= 5) {
          title = "Spring Hike";
        } else if (now.month >= 6 && now.month <= 8) {
          title = "Summer Hike";
        } else if (now.month >= 9 && now.month <= 11) {
          title = "Autumn Hike";
        }
      } else {
        title = _title!;
      }

      // Get munro completion date and time
      var now = DateTime.now();

      // Get summitDateTime by combining date and time
      DateTime dateTimeCompleted = DateTime(
        _completionDate?.year ?? now.year,
        _completionDate?.month ?? now.month,
        _completionDate?.day ?? now.day,
        _completionStartTime?.hour ?? now.hour,
        _completionStartTime?.minute ?? now.minute,
      );

      // Create post object
      Post post = Post(
        authorId: authorId,
        title: title,
        description: _description,
        dateTimeCreated: now,
        privacy: _postPrivacy ?? Privacy.public,
      );

      // Send to database
      String postId = await _postsRepository.create(post: post);

      // Log event
      _analytics.track(
        AnalyticsEvent.createPost,
        props: {
          AnalyticsProp.postId: postId,
          AnalyticsProp.description: _description != null && _description!.isNotEmpty,
          // Strava-derived values must never reach analytics (API Policy 5.4).
          if (!_prefilledFromStrava) ...{
            AnalyticsProp.completionDate: _completionDate?.toIso8601String(),
            AnalyticsProp.completionStartTime:
                _completionStartTime != null ? "${_completionStartTime!.hour}:${_completionStartTime!.minute}" : null,
            AnalyticsProp.completionDuration: _completionDuration?.inSeconds,
          },
          AnalyticsProp.privacy: post.privacy,
          AnalyticsProp.munroCompletionsAdded: selectedMunroIds.length,
          AnalyticsProp.imagesAdded:
              addedImageUrlsMap.values.fold<int>(0, (previousValue, element) => previousValue + element.length),
        },
      );

      _analytics.incrementProfileProperty('munros_logged', selectedMunroIds.length.toDouble());

      // Complete munros
      await _munroCompletionState.markMunrosAsCompleted(
        munroIds: selectedMunroIds.toList(),
        dateTimeCompleted: dateTimeCompleted,
        completionDate: _completionDate,
        completionStartTime: _completionStartTime,
        completionDuration: _completionDuration,
        postId: postId,
      );

      // Upload munro pictures
      await uploadMunroPictures(
        postId: postId,
        imageURLsMap: addedImageUrlsMap,
        privacy: post.privacy,
      );

      // Update state
      setStatus = CreatePostStatus.loaded;
      return post.copyWith(
        uid: postId,
        completionDate: _completionDate,
        completionStartTime: _completionStartTime,
        completionDuration: _completionDuration,
        imageUrlsMap: addedImageUrlsMap,
      );
    } catch (error, stackTrace) {
      _logger.error(
        'Create post failed',
        error: error,
        stackTrace: stackTrace,
        context: {
          'reason': _failureReason(error),
          'selected_munro_count': selectedMunroIds.length,
          'images_added': _addedImages.values.fold<int>(0, (sum, list) => sum + list.length),
        },
      );
      _analytics.track(
        AnalyticsEvent.postCreateFailed,
        props: {
          AnalyticsProp.reason: _failureReason(error),
          AnalyticsProp.selectedMunroCount: selectedMunroIds.length,
          AnalyticsProp.imagesAdded: _addedImages.values.fold<int>(0, (sum, list) => sum + list.length),
        },
      );
      setError = Error(message: "There was an issue uploading your post. Please try again");
      return null;
    }
  }

  String _failureReason(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('socket') || text.contains('network') || text.contains('connection')) {
      return 'network';
    }
    if (text.contains('timeout')) return 'timeout';
    if (text.contains('permission') || text.contains('denied') || text.contains('unauthorized')) {
      return 'permission';
    }
    if (text.contains('storage') || text.contains('upload')) return 'storage';
    return 'unknown';
  }

  Future<Post?> editPost() async {
    try {
      setStatus = CreatePostStatus.loading;

      // Get the original post
      Map<int, List<String>> addedImageUrlsMap = {};

      try {
        for (int munroId in _addedImages.keys) {
          for (File image in _addedImages[munroId]!) {
            String imageURL = await _storageRepository.uploadImage(imageFile: image, type: ImageUploadType.post);
            if (addedImageUrlsMap[munroId] == null) {
              addedImageUrlsMap[munroId] = [];
            }
            addedImageUrlsMap[munroId]!.add(imageURL);
          }
        }
      } catch (error) {
        _analytics.track(
          AnalyticsEvent.photoUploadFailed,
          props: {
            AnalyticsProp.source: AnalyticsEvent.editPost,
            AnalyticsProp.imagesAdded: _addedImages.values.fold<int>(0, (sum, list) => sum + list.length),
          },
        );
        rethrow;
      }

      // Create post object
      Post post = _editingPost!;

      // Get summitDateTime by combining date and time
      DateTime dateTimeCompleted = DateTime(
        _completionDate?.year ?? post.dateTimeCompleted!.year,
        _completionDate?.month ?? post.dateTimeCompleted!.month,
        _completionDate?.day ?? post.dateTimeCompleted!.day,
        _completionStartTime?.hour ?? post.dateTimeCompleted!.hour,
        _completionStartTime?.minute ?? post.dateTimeCompleted!.minute,
      );

      Post newPost = post.copyWith(
        title: _title,
        description: _description,
        completionDate: _completionDate,
        completionStartTime: _completionStartTime,
        completionDuration: _completionDuration,
        privacy: _postPrivacy ?? Privacy.public,
      );

      // Send to database
      await _postsRepository.update(post: newPost);

      _munroCompletionState.markMunrosAsCompleted(
        munroIds: _addedMunroIds.toList(),
        dateTimeCompleted: dateTimeCompleted,
        completionDate: _completionDate,
        completionStartTime: _completionStartTime,
        completionDuration: _completionDuration,
        postId: post.uid,
      );

      _munroCompletionState.removeCompletionsByMunroIdsAndPost(
        munroIds: _deletedMunroIds.toList(),
        postId: post.uid,
      );

      _munroCompletionState.updateMunroCompletionsByMunroIdsAndPost(
        munroIds: _existingMunroIds.toList(),
        dateTimeCompleted: dateTimeCompleted,
        completionDate: _completionDate,
        completionStartTime: _completionStartTime,
        completionDuration: _completionDuration,
        postId: post.uid,
      );

      await uploadMunroPictures(
        postId: post.uid,
        imageURLsMap: addedImageUrlsMap,
        privacy: newPost.privacy,
      );

      // Delete images that aren't needed anymore
      await deleteMunroPictures(
        postId: post.uid,
        imageURLs: deletedImages.toList(),
      );

      // Update post in state
      Map<int, List<String>> updatedImageURLsMap = {...existingImages, ...addedImageUrlsMap};

      Post newPostState = newPost.copyWith(imageUrlsMap: updatedImageURLsMap);

      setStatus = CreatePostStatus.loaded;

      _analytics.track(
        AnalyticsEvent.editPost,
        props: {
          AnalyticsProp.postId: post.uid,
          // Strava-derived values must never reach analytics (API Policy 5.4).
          if (!_prefilledFromStrava) ...{
            AnalyticsProp.completionDate: _completionDate?.toIso8601String(),
            AnalyticsProp.completionStartTime:
                _completionStartTime != null ? "${_completionStartTime!.hour}:${_completionStartTime!.minute}" : null,
            AnalyticsProp.completionDuration: _completionDuration?.inSeconds,
          },
          AnalyticsProp.privacy: post.privacy,
          AnalyticsProp.munroCompletionsAdded: selectedMunroIds.length,
          AnalyticsProp.imagesAdded:
              addedImageUrlsMap.values.fold<int>(0, (previousValue, element) => previousValue + element.length),
        },
      );
      return newPostState;
    } catch (error, stackTrace) {
      _logger.error(
        'Edit post failed',
        error: error,
        stackTrace: stackTrace,
        context: {
          'reason': _failureReason(error),
          'images_added': _addedImages.values.fold<int>(0, (sum, list) => sum + list.length),
        },
      );
      setError = Error(message: "There was an issue uploading your post. Please try again");
      return null;
    }
  }

  Future<void> uploadMunroPictures({
    required String postId,
    required Map<int, List<String>> imageURLsMap,
    required String privacy,
  }) async {
    if (_userState.currentUser == null) return;

    List<MunroPicture> munroPictures = [];

    imageURLsMap.forEach((munroId, imageURLs) async {
      for (String imageURL in imageURLs) {
        munroPictures.add(MunroPicture(
          uid: "",
          munroId: munroId,
          authorId: _userState.currentUser!.uid!,
          imageUrl: imageURL,
          postId: postId,
          privacy: privacy,
        ));
      }
    });

    await _munroPicturesRepository.createMunroPictures(munroPictures: munroPictures);
  }

  Future deleteMunroPictures({
    required String postId,
    required List<String> imageURLs,
  }) async {
    await _munroPicturesRepository.deleteMunroPicturesByUrls(imageURLs: imageURLs);

    for (String imageURL in imageURLs) {
      await _storageRepository.deleteByUrl(imageURL);
    }
  }

  Future deletePost({required Post post}) async {
    try {
      _postsRepository.deletePostWithUID(uid: post.uid);
      _analytics.track(
        AnalyticsEvent.deletePost,
        props: {
          AnalyticsProp.postId: post.uid,
        },
      );
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      _status = CreatePostStatus.error;
      notifyListeners();
    }
  }

  set setStatus(CreatePostStatus searchStatus) {
    _status = searchStatus;
    notifyListeners();
  }

  set setError(Error error) {
    _status = CreatePostStatus.error;
    _error = error;
    notifyListeners();
  }

  set setTitle(String? title) {
    _title = title;
    notifyListeners();
  }

  set setDescription(String? description) {
    _description = description;
    notifyListeners();
  }

  set setCompletionDate(DateTime? completionDate) {
    _completionDate = completionDate;
    notifyListeners();
  }

  set setCompletionStartTime(TimeOfDay? completionStartTime) {
    _completionStartTime = completionStartTime;
    notifyListeners();
  }

  set setCompletionDuration(Duration? completionDuration) {
    _completionDuration = completionDuration;
    notifyListeners();
  }

  set setPostPrivacy(String? postPrivacy) {
    _postPrivacy = postPrivacy;
    notifyListeners();
  }

  set loadPost(Post post) {
    _editingPost = post;
    _title = post.title;
    _completionDate = post.completionDate;
    _completionStartTime = post.completionStartTime;
    _completionDuration = post.completionDuration;
    _description = post.description;
    _existingImages = post.imageUrlsMap;
    _addedImages = {};
    _deletedImages = {};
    _existingMunroIds = post.includedMunroIds.toSet();
    _addedMunroIds = {};
    _deletedMunroIds = {};
    _postPrivacy = post.privacy;
    notifyListeners();
  }

  /// Prefills a post from a confirmed Strava match. It starts as private so
  /// nothing from Strava is shown to anyone else unless the user explicitly
  /// chooses to share it (API Policy 2.3, 5.13).
  void prefillFromStravaActivity({required List<int> munroIds, required StravaActivity activity}) {
    final startDate = activity.startDate;
    _addedMunroIds.addAll(munroIds);
    _completionDate = DateTime(startDate.year, startDate.month, startDate.day);
    _completionStartTime = TimeOfDay.fromDateTime(startDate);
    _completionDuration = activity.durationS != null ? Duration(seconds: activity.durationS!.toInt()) : null;
    _postPrivacy = Privacy.private;
    _prefilledFromStrava = true;
    notifyListeners();
  }

  void addMunro(int munroId) {
    _addedMunroIds.add(munroId);
    notifyListeners();
  }

  void removeMunro(int munroId) {
    if (_existingMunroIds.contains(munroId)) {
      _existingMunroIds.remove(munroId);
      _deletedMunroIds.add(munroId);
    }
    if (_addedMunroIds.contains(munroId)) {
      _addedMunroIds.remove(munroId);
      _deletedMunroIds.add(munroId);
    }

    if (_existingImages.keys.contains(munroId)) {
      _deletedImages.addAll(_existingImages[munroId]!);
      _existingImages.remove(munroId);
    }

    if (_addedImages.keys.contains(munroId)) {
      _addedImages.remove(munroId);
    }

    notifyListeners();
  }

  void addImage({required int munroId, required File image}) {
    if (_addedImages[munroId] == null) _addedImages[munroId] = [];

    _addedImages[munroId]!.add(image);

    notifyListeners();
  }

  void removeImage({required int munroId, required int index}) {
    if (_addedImages[munroId] == null) return;

    _addedImages[munroId]!.removeAt(index);
    notifyListeners();
  }

  void removeExistingImage({required int munroId, required String url}) {
    if (_existingImages[munroId] == null) return;
    if (_existingImages[munroId]!.contains(url)) {
      _existingImages[munroId]!.remove(url);
    }
    _deletedImages.add(url);
    notifyListeners();
  }

  void reset() {
    _title = null;
    _description = null;
    _completionDate = null;
    _completionStartTime = null;
    _completionDuration = null;
    _editingPost = null;
    _existingImages = {};
    _addedImages = {};
    _deletedImages = {};
    _existingMunroIds = {};
    _addedMunroIds = {};
    _deletedMunroIds = {};
    _postPrivacy = null;
    _prefilledFromStrava = false;
    _error = Error();
    _status = CreatePostStatus.initial;
  }
}

enum CreatePostStatus { initial, loading, loaded, error }
