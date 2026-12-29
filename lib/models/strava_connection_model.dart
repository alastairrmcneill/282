/// The Strava tokens stay server side.
class StravaConnection {
  final DateTime connectedAt;
  final DateTime? revokedAt;

  const StravaConnection({required this.connectedAt, this.revokedAt});

  factory StravaConnection.fromJSON(Map<String, dynamic> json) {
    final revokedAt = json[StravaConnectionFields.revokedAt] as String?;
    return StravaConnection(
      connectedAt: DateTime.parse(json[StravaConnectionFields.connectedAt] as String),
      revokedAt: revokedAt == null ? null : DateTime.parse(revokedAt),
    );
  }
}

class StravaConnectionFields {
  static const String userId = 'user_id';
  static const String connectedAt = 'connected_at';
  static const String revokedAt = 'revoked_at';
}
