import 'analytics_taxonomy.dart';

abstract class Analytics {
  Future<void> track(AnalyticsEvent event, {Map<AnalyticsProp, Object?>? props});

  /// Starts a timer so the next [event] tracked carries a `$duration` property.
  Future<void> timeEvent(AnalyticsEvent event);

  /// Also marks every subsequent event as coming from a logged-in user.
  Future<void> identify(String userId);

  /// Clears identity and super properties, then restores the logged-out defaults.
  Future<void> reset();

  /// Attached to every subsequent event, so events can be segmented by user type at the time they happened.
  Future<void> registerSuperProperties(Map<AnalyticsProp, Object?> props);

  Future<void> setProfileProperties(Map<AnalyticsProp, Object?> props);

  /// Only sets values not already on the profile. Use for immutable facts like signup date.
  Future<void> setProfilePropertiesOnce(Map<AnalyticsProp, Object?> props);
}
