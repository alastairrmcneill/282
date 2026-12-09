import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakePushNotificationRepository implements PushNotificationRepository {
  static const _authorized = NotificationSettings(
    alert: AppleNotificationSetting.enabled,
    announcement: AppleNotificationSetting.disabled,
    authorizationStatus: AuthorizationStatus.authorized,
    badge: AppleNotificationSetting.enabled,
    carPlay: AppleNotificationSetting.disabled,
    lockScreen: AppleNotificationSetting.enabled,
    notificationCenter: AppleNotificationSetting.enabled,
    showPreviews: AppleShowPreviewSetting.always,
    timeSensitive: AppleNotificationSetting.disabled,
    criticalAlert: AppleNotificationSetting.disabled,
    sound: AppleNotificationSetting.enabled,
    providesAppNotificationSettings: AppleNotificationSetting.disabled,
  );

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<RemoteMessage> get onForegroundMessage => const Stream.empty();

  @override
  Stream<RemoteMessage> get onNotificationOpened => const Stream.empty();

  @override
  Future<NotificationSettings> requestPermission() async => _authorized;

  @override
  Future<NotificationSettings> getNotificationSettings() async => _authorized;

  @override
  Future<String?> getToken() async => 'maestro-fcm-token';

  @override
  Future<void> deleteToken() async {}

  @override
  Future<RemoteMessage?> getInitialMessage() async => null;
}
