class StravaActivity {
  final int id;
  final String activityType;
  final String name;
  final DateTime startDate;
  final double? durationS;
  final double? distanceM;
  final double? elevationGainM;

  // Only returned by the history scan, for matching. Never stored.
  final double? startLat;
  final double? startLng;
  final double? endLat;
  final double? endLng;
  final double? elevHighM;
  final String? polyline;

  const StravaActivity({
    required this.id,
    required this.activityType,
    required this.name,
    required this.startDate,
    this.durationS,
    this.distanceM,
    this.elevationGainM,
    this.startLat,
    this.startLng,
    this.endLat,
    this.endLng,
    this.elevHighM,
    this.polyline,
  });

  Uri get stravaUrl => Uri.https('www.strava.com', '/activities/$id');

  Duration? get duration => durationS == null ? null : Duration(seconds: durationS!.toInt());

  static StravaActivity fromJSON(Map<String, dynamic> json) {
    double? number(String field) => (json[field] as num?)?.toDouble();

    return StravaActivity(
      id: json[StravaActivityFields.id] as int,
      activityType: json[StravaActivityFields.activityType] as String,
      name: json[StravaActivityFields.name] as String,
      startDate: DateTime.parse(json[StravaActivityFields.startDate] as String),
      durationS: number(StravaActivityFields.durationS),
      distanceM: number(StravaActivityFields.distanceM),
      elevationGainM: number(StravaActivityFields.elevationGainM),
      startLat: number(StravaActivityFields.startLat),
      startLng: number(StravaActivityFields.startLng),
      endLat: number(StravaActivityFields.endLat),
      endLng: number(StravaActivityFields.endLng),
      elevHighM: number(StravaActivityFields.elevHighM),
      polyline: json[StravaActivityFields.polyline] as String?,
    );
  }
}

class StravaActivityFields {
  static const String id = 'id';
  static const String activityType = 'activity_type';
  static const String name = 'name';
  static const String startDate = 'start_date';
  static const String durationS = 'duration_s';
  static const String distanceM = 'distance_m';
  static const String elevationGainM = 'elevation_gain_m';
  static const String startLat = 'start_lat';
  static const String startLng = 'start_lng';
  static const String endLat = 'end_lat';
  static const String endLng = 'end_lng';
  static const String elevHighM = 'elev_high_m';
  static const String polyline = 'polyline';
}
