import 'package:flutter/foundation.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';
import 'package:two_eight_two/config/onboarding_config.dart';
import 'package:two_eight_two/logging/logging.dart';

import 'analytics_base.dart';
import 'analytics_taxonomy.dart';

class MixpanelAnalytics implements Analytics {
  final Mixpanel _mixpanel;
  final Logger _logger;

  MixpanelAnalytics(this._mixpanel, this._logger) {
    _registerDefaults(isLoggedIn: null);
  }

  /// Null values are dropped so call sites can pass optional props without `if` guards.
  @visibleForTesting
  static Map<String, Object?> serialize(Map<AnalyticsProp, Object?>? props) => {
        for (final MapEntry(:key, :value) in (props ?? const {}).entries)
          if (value != null)
            key.wireName: switch (value) {
              AnalyticsKey v => v.wireName,
              DateTime v => v.toUtc().toIso8601String(),
              _ => value,
            },
      };

  Future<void> _guard(String action, Future<void> Function() body) async {
    try {
      await body();
    } catch (e, st) {
      _logger.error('Analytics.$action failed: $e', stackTrace: st);
    }
  }

  Future<void> _registerDefaults({required bool? isLoggedIn}) => registerSuperProperties({
        AnalyticsProp.onboardingVersion: onboardingVersion,
        AnalyticsProp.isLoggedIn: isLoggedIn,
      });

  @override
  Future<void> track(AnalyticsEvent event, {Map<AnalyticsProp, Object?>? props}) => _guard('track(${event.wireName})', () {
        final properties = serialize(props);
        if (kDebugMode) debugPrint('📊 ${event.wireName} $properties');
        return _mixpanel.track(event.wireName, properties: properties);
      });

  @override
  Future<void> timeEvent(AnalyticsEvent event) => _guard('timeEvent', () async => _mixpanel.timeEvent(event.wireName));

  @override
  Future<void> identify(String userId) => _guard('identify', () async {
        await _mixpanel.identify(userId);
        await registerSuperProperties({AnalyticsProp.isLoggedIn: true});
      });

  @override
  Future<void> reset() => _guard('reset', () async {
        await _mixpanel.reset();
        await _registerDefaults(isLoggedIn: false);
      });

  @override
  Future<void> registerSuperProperties(Map<AnalyticsProp, Object?> props) =>
      _guard('registerSuperProperties', () => _mixpanel.registerSuperProperties(serialize(props)));

  @override
  Future<void> setProfileProperties(Map<AnalyticsProp, Object?> props) =>
      _guard('setProfileProperties', () async => serialize(props).forEach(_mixpanel.getPeople().set));

  @override
  Future<void> setProfilePropertiesOnce(Map<AnalyticsProp, Object?> props) =>
      _guard('setProfilePropertiesOnce', () async => serialize(props).forEach(_mixpanel.getPeople().setOnce));
}
