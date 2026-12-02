import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:two_eight_two/models/models.dart';

class YearInReviewRepository {
  final SupabaseClient _db;
  YearInReviewRepository(this._db);

  // Caller identity comes from the JWT server-side.
  Future<YearInReviewCommunity?> getCommunityStats({required int year}) async {
    final List<dynamic> response = await _db.rpc(
      'get_year_in_review',
      params: {'p_year': year},
    );

    if (response.isEmpty) return null;
    return YearInReviewCommunity.fromJSON(response.first as Map<String, dynamic>);
  }
}
