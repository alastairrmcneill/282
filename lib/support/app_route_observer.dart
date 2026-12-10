import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/app.dart';
import 'package:two_eight_two/screens/screens.dart';

class AppRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  AppRouteObserver(this._analytics);

  final Analytics _analytics;

  String? _previousScreen;
  DateTime? _previousScreenStartTime;

  @override
  void didPush(Route route, Route? previousRoute) {
    _trackRoute(route);
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _trackRoute(newRoute);
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _trackRoute(previousRoute);
    super.didPop(route, previousRoute);
  }

  void _trackRoute(Route? route) {
    final screen = _getScreenName(route);
    if (screen != null) updateCurrentScreen(screen);
  }

  /// For in-page navigation (tabs, segmented views) that doesn't push a route.
  void updateCurrentScreen(String newScreen) {
    if (newScreen == _previousScreen) return;

    final now = DateTime.now();
    final startTime = _previousScreenStartTime;

    // duration_seconds is time spent on previous_screen.
    _analytics.track(
      AnalyticsEvent.screenViewed,
      props: {
        AnalyticsProp.screen: newScreen,
        AnalyticsProp.previousScreen: _previousScreen,
        if (startTime != null) AnalyticsProp.durationSeconds: now.difference(startTime).inSeconds,
      },
    );

    _previousScreen = newScreen;
    _previousScreenStartTime = now;
  }

  String? _getScreenName(Route? route) {
    if (route is PageRoute) {
      final name = route.settings.name;
      if (name != null && name.isNotEmpty) {
        if (name == '/' || name == HomeScreen.route) {
          return homeScreenKey.currentState?.currentTabRoute;
        }
        return name;
      }
    }
    return null;
  }
}
