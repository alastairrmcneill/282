import 'package:flutter/foundation.dart';
import 'package:two_eight_two/analytics/analytics.dart';

class ConsoleAnalytics implements Analytics {
  const ConsoleAnalytics();

  @override
  Future<void> track(String name, {Map<String, Object?>? props}) async =>
      debugPrint('[maestro] track $name ${props ?? const {}}');

  @override
  Future<void> identify(String userId) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> registerSuperProperty(String key, Object? value) async {}

  @override
  Future<void> setProfileProperties(Map<String, Object?> props) async {}

  @override
  Future<void> setProfilePropertiesOnce(Map<String, Object?> props) async {}

  @override
  Future<void> incrementProfileProperty(String prop, double by) async {}
}
