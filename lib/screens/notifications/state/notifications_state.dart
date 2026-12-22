import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class NotificationsState extends ChangeNotifier {
  final NotificationsRepository _repository;
  final UserState _userState;
  final Analytics _analytics;
  final Logger _logger;
  NotificationsState(
    this._repository,
    this._userState,
    this._analytics,
    this._logger,
  );

  NotificationsStatus _status = NotificationsStatus.initial;
  Error _error = Error();
  List<Notif> _notifications = [];
  bool _hasReachedEnd = false;

  NotificationsStatus get status => _status;
  Error get error => _error;
  List<Notif> get notifications => _notifications;

  Future<void> getUserNotifications({bool isRefresh = false}) async {
    _hasReachedEnd = false;
    try {
      // Set Status
      if (!isRefresh) setStatus = NotificationsStatus.loading;

      List<String> blockedUsers = _userState.blockedUsers;

      // Read comments for post
      _notifications = await _repository.readUserNotifs(
        userId: _userState.currentUser?.uid ?? "",
        excludedSourceIds: blockedUsers,
      );

      // Update status
      setStatus = NotificationsStatus.loaded;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      if (isRefresh) return;
      setError = Error(
        code: error.toString(),
        message: "There was an issue retreiving your notifications. Please try again.",
      );
    }
  }

  Future<void> paginateUserNotifications() async {
    try {
      if (_hasReachedEnd) return;
      setStatus = NotificationsStatus.paginating;

      List<String> blockedUsers = _userState.blockedUsers;

      // Add posts from database
      final newNotifications = await _repository.readUserNotifs(
        userId: _userState.currentUser?.uid ?? "",
        excludedSourceIds: blockedUsers,
        offset: _notifications.length,
      );

      if (newNotifications.isEmpty) {
        _hasReachedEnd = true;
      }
      addNotifications = newNotifications;

      setStatus = NotificationsStatus.loaded;
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(
        code: error.toString(),
        message: "There was an issue retreiving your notifications. Please try again.",
      );
    }
  }

  Future<void> markNotificationAsRead(Notif notification) async {
    try {
      Notif newNotification = notification.copyWith(read: true);

      await _repository.updateNotif(notification: newNotification);

      int index = _notifications.indexWhere((element) => notification.uid == element.uid);
      if (index == -1) return;
      _notifications[index] = newNotification;

      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(
        code: error.toString(),
        message: "There was an issue marking your notification as done. Please try again.",
      );
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    try {
      final unreadCount = _notifications.where((notif) => !notif.read).length;
      if (unreadCount > 0) {
        _analytics.track(
          AnalyticsEvent.notificationsMarkAllReadTapped,
          props: {AnalyticsProp.notificationCount: unreadCount},
        );
      }
      for (Notif notification in _notifications.where((notif) => !notif.read)) {
        Notif newNotification = notification.copyWith(read: true);
        await _repository.updateNotif(notification: newNotification);
      }

      for (int i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(read: true);
      }

      notifyListeners();
    } catch (error, stackTrace) {
      _logger.error(error.toString(), stackTrace: stackTrace);
      setError = Error(
        code: error.toString(),
        message: "There was an issue marking your notifications as done. Please try again.",
      );
    }
  }

  set setStatus(NotificationsStatus searchStatus) {
    _status = searchStatus;
    notifyListeners();
  }

  set setError(Error error) {
    _status = NotificationsStatus.error;
    _error = error;
    notifyListeners();
  }

  set setNotifications(List<Notif> notifications) {
    _notifications = notifications;
    notifyListeners();
  }

  set addNotifications(List<Notif> notifications) {
    _notifications.addAll(notifications);
    notifyListeners();
  }

  void reset() {
    _status = NotificationsStatus.initial;
    _error = Error();
    _notifications = [];
    _hasReachedEnd = false;
    notifyListeners();
  }
}

enum NotificationsStatus { initial, loading, loaded, paginating, error }
