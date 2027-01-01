enum MunroMatchStatus { pending, confirmed, rejected }

class MunroMatch {
  final String id;
  final int munroId;
  final int stravaActivityId;

  const MunroMatch({
    required this.id,
    required this.munroId,
    required this.stravaActivityId,
  });

  static MunroMatch fromJSON(Map<String, dynamic> json) {
    return MunroMatch(
      id: json[MunroMatchFields.id] as String,
      munroId: json[MunroMatchFields.munroId] as int,
      stravaActivityId: json[MunroMatchFields.stravaActivityId] as int,
    );
  }
}

class MunroMatchFields {
  static const String id = 'id';
  static const String userId = 'user_id';
  static const String munroId = 'munro_id';
  static const String stravaActivityId = 'strava_activity_id';
  static const String status = 'status';
  static const String detectedAt = 'detected_at';
}
