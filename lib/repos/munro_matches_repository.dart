import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:two_eight_two/models/models.dart';

class MunroMatchesRepository {
  final SupabaseClient _db;
  MunroMatchesRepository(this._db);

  SupabaseQueryBuilder get _table => _db.from('munro_matches');

  Future<List<PendingActivityReview>> getUsersPendingActivityReviews({required String userId}) async {
    final response = await _table
        .select('*, strava_activities(*)')
        .eq(MunroMatchFields.userId, userId)
        .eq(MunroMatchFields.status, MunroMatchStatus.pending.name)
        .order(MunroMatchFields.detectedAt, ascending: false);

    final reviews = <int, PendingActivityReview>{};

    for (final row in response) {
      final match = MunroMatch.fromJSON(row);
      reviews
          .putIfAbsent(
            match.stravaActivityId,
            () => PendingActivityReview(
              activity: StravaActivity.fromJSON(row['strava_activities'] as Map<String, dynamic>),
              matches: [],
            ),
          )
          .matches
          .add(match);
    }

    return reviews.values.toList();
  }

  Future<void> updateMatchesStatus({
    required List<String> matchIds,
    required MunroMatchStatus status,
  }) async {
    if (matchIds.isEmpty) return;
    await _table.update({MunroMatchFields.status: status.name}).inFilter(MunroMatchFields.id, matchIds);
  }
}
