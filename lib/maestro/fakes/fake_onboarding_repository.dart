import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository(this._backend);

  final FakeBackend _backend;

  @override
  Future<List<OnboardingFeedPost>> fetchFeedPosts() {
    return _backend.run('onboarding.fetchFeedPosts', () => _backend.onboardingFeedPosts);
  }

  @override
  Future<OnboardingTotals> fetchTotals() {
    return _backend.run('onboarding.fetchTotals', () => _backend.onboardingTotals);
  }

  @override
  Future<List<OnboardingAchievements>> fetchAchievements() {
    return _backend.run('onboarding.fetchAchievements', () => _backend.onboardingAchievements);
  }
}
