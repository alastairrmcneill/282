import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeMunroPicturesRepository implements MunroPicturesRepository {
  FakeMunroPicturesRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<List<MunroPicture>> readMunroPictures({
    required int munroId,
    required List<String> excludedAuthorIds,
    int offset = 0,
    int count = 18,
  }) {
    return _backend.run('munroPictures.readMunroPictures', () {
      final pictures = _backend.pictures
          .where((p) => p.munroId == munroId && p.privacy == Privacy.public && !excludedAuthorIds.contains(p.authorId))
          .toList();
      return _backend.page(_newestFirst(pictures), offset: offset, pageSize: count);
    });
  }

  @override
  Future<List<MunroPicture>> readProfilePictures({
    required String profileId,
    required List<String> excludedAuthorIds,
    int offset = 0,
    int count = 18,
  }) {
    return _backend.run('munroPictures.readProfilePictures', () {
      final ownProfile = profileId == _backend.currentUserId;
      final pictures = _backend.pictures
          .where((p) =>
              p.authorId == profileId &&
              !excludedAuthorIds.contains(p.authorId) &&
              (ownProfile || p.privacy == Privacy.public))
          .toList();
      return _backend.page(_newestFirst(pictures), offset: offset, pageSize: count);
    });
  }

  @override
  Future<void> createMunroPictures({required List<MunroPicture> munroPictures}) {
    return _backend.run('munroPictures.createMunroPictures', () {
      for (final picture in munroPictures) {
        _backend.pictures.add(MunroPicture(
          uid: _backend.newId('picture'),
          munroId: picture.munroId,
          authorId: picture.authorId,
          imageUrl: picture.imageUrl,
          dateTime: DateTime.now(),
          postId: picture.postId,
          privacy: picture.privacy,
        ));
      }
    });
  }

  @override
  Future deleteMunroPicturesByUrls({required List<String> imageURLs}) {
    return _backend.run('munroPictures.deleteMunroPicturesByUrls', () {
      _backend.pictures.removeWhere((p) => imageURLs.contains(p.imageUrl));
    });
  }

  List<MunroPicture> _newestFirst(List<MunroPicture> pictures) =>
      pictures..sort((a, b) => (b.dateTime ?? DateTime(0)).compareTo(a.dateTime ?? DateTime(0)));
}
