import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:two_eight_two/helpers/helpers.dart';
import 'package:two_eight_two/models/models.dart';

class OnboardingRepository {
  final SupabaseClient _db;

  OnboardingRepository(this._db);

  SupabaseQueryBuilder get _totals => _db.from('vu_onboarding_totals');

  Future<OnboardingTotals> fetchTotals() async {
    final response = await withNetworkRetry(() => _totals.select().single());

    return OnboardingTotals.fromMap(response);
  }
}
