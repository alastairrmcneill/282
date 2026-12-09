import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<List<Notif>> readUserNotifs({
    required String userId,
    List<String>? excludedSourceIds,
    int offset = 0,
  }) {
    return _backend.run('notifications.readUserNotifs', () {
      final notifications = _backend.notifications
          .where((n) => n.targetId == userId && !(excludedSourceIds ?? const []).contains(n.sourceId))
          .toList()
        ..sort((a, b) {
          if (a.read != b.read) return a.read ? 1 : -1;
          return b.dateTime.compareTo(a.dateTime);
        });
      return _backend.page(notifications, offset: offset, pageSize: 100);
    });
  }

  @override
  Future updateNotif({required Notif notification}) {
    return _backend.run('notifications.updateNotif', () {
      final index = _backend.notifications.indexWhere((n) => n.uid == notification.uid);
      if (index != -1) _backend.notifications[index] = notification;
    });
  }
}
