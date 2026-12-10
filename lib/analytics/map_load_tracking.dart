import 'package:flutter/widgets.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'analytics_context.dart';
import 'analytics_taxonomy.dart';

const _cooldown = Duration(minutes: 1);
final Map<String, DateTime> _lastReported = {};

void trackMapLoadFailure(
  BuildContext context,
  AnalyticsSurface surface,
  MapLoadingErrorEventData data,
) {
  final key = '${surface.name}:${data.type.name}';
  final now = DateTime.now();
  final last = _lastReported[key];
  if (last != null && now.difference(last) < _cooldown) return;
  _lastReported[key] = now;

  context.analytics.track(
    AnalyticsEvent.mapLoadFailed,
    props: {
      AnalyticsProp.surface: surface,
      AnalyticsProp.reason: data.type.name,
      AnalyticsProp.source: data.sourceId,
    },
  );
}
