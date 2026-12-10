import 'package:two_eight_two/repos/repos.dart';

class FakeFcmTokenRepository implements FcmTokenRepository {
  @override
  Future<void> upsertToken({
    required String userId,
    required String deviceId,
    required String token,
    required String platform,
    String? appVersion,
    String? osVersion,
    String? deviceModel,
  }) async {}

  @override
  Future<void> setTokenPushEnabled({required String userId, required String deviceId, required bool enabled}) async {}

  @override
  Future<void> deactivateToken({required String userId, required String deviceId}) async {}

  @override
  Future<void> activateToken({required String userId, required String deviceId}) async {}

  @override
  Future<void> deleteToken({required String userId, required String deviceId}) async {}

  @override
  Future<void> deleteTokenByValue(String token) async {}

  @override
  Future<List<Map<String, dynamic>>> getMyDevices(String userId) async => [];

  @override
  Future<void> updateLastUsedAt({required String userId, required String deviceId}) async {}
}
