import 'dart:io';

import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeStorageRepository implements StorageRepository {
  FakeStorageRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<String> uploadImage({required File imageFile, required ImageUploadType type}) {
    return _backend.run('storage.uploadImage', () => _backend.munros.first.pictureURL);
  }

  @override
  Future<void> deleteByUrl(String imageUrl) => _backend.run('storage.deleteByUrl', () {});
}
