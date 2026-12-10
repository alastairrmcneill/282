import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/fakes/fakes.dart';
import 'package:two_eight_two/maestro/harness/console_analytics.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/support/app_route_observer.dart';

/// Mirrors `buildRepositories` in app_providers.dart, with every network or
/// native-plugin backed repository swapped for a fake over [backend].
/// Preference-backed repositories stay real so persisted state behaves as in
/// production.
List<SingleChildWidget> buildMaestroRepositories(
  FakeBackend backend,
  SharedPreferences sharedPreferences,
  PackageInfo packageInfo, {
  required bool longText,
}) =>
    [
      Provider<AuthRepository>(create: (_) => FakeAuthRepository(backend)),
      Provider<MunroRepository>(create: (_) => FakeMunroRepository(backend)),
      Provider<MunroCompletionsRepository>(create: (_) => FakeMunroCompletionsRepository(backend)),
      Provider<UserRepository>(create: (_) => FakeUserRepository(backend)),
      Provider<BlockedUserRepository>(create: (_) => FakeBlockedUserRepository(backend)),
      Provider<CommentsRepository>(create: (_) => FakeCommentsRepository(backend)),
      Provider<FeedbackRepository>(create: (_) => FakeFeedbackRepository(backend)),
      Provider<FollowersRepository>(create: (_) => FakeFollowersRepository(backend)),
      Provider<LikesRepository>(create: (_) => FakeLikesRepository(backend)),
      Provider<MunroPicturesRepository>(create: (_) => FakeMunroPicturesRepository(backend)),
      Provider<NotificationsRepository>(create: (_) => FakeNotificationsRepository(backend)),
      Provider<PostsRepository>(create: (_) => FakePostsRepository(backend)),
      Provider<ProfileRepository>(create: (_) => FakeProfileRepository(backend)),
      Provider<ReportRepository>(create: (_) => FakeReportRepository(backend)),
      Provider<ReviewsRepository>(create: (_) => FakeReviewsRepository(backend)),
      Provider<SavedListRepository>(create: (_) => FakeSavedListRepository(backend)),
      Provider<SavedListMunroRepository>(create: (_) => FakeSavedListMunroRepository(backend)),
      Provider<UserAchievementsRepository>(create: (_) => FakeUserAchievementsRepository(backend)),
      Provider<GlobalCompletionCountRepository>(create: (_) => FakeGlobalCompletionCountRepository(backend)),
      Provider<OnboardingRepository>(create: (_) => FakeOnboardingRepository(backend)),
      Provider(create: (_) => SettingsRepository(sharedPreferences)),
      Provider(create: (_) => AppFlagsRepository(sharedPreferences)),
      Provider(create: (_) => LocalStorageRepository(sharedPreferences)),
      Provider<AgeGateRepository>(create: (_) => FakeAgeGateRepository(backend)),
      Provider<WeartherRepository>(create: (_) => FakeWeatherRepository(backend, longText: longText)),
      Provider<ShareLinkRepository>(create: (_) => FakeShareLinkRepository()),
      Provider<Analytics>(create: (_) => const ConsoleAnalytics()),
      Provider<AppRouteObserver>(create: (ctx) => AppRouteObserver(ctx.read<Analytics>())),
      Provider<StorageRepository>(create: (_) => FakeStorageRepository(backend)),
      Provider<RemoteConfigRespository>(create: (_) => FakeRemoteConfigRepository(backend)),
      Provider<DeepLinkRepository>(create: (_) => FakeDeepLinkRepository()),
      Provider<PushNotificationRepository>(create: (_) => FakePushNotificationRepository()),
      Provider<FcmTokenRepository>(create: (_) => FakeFcmTokenRepository()),
      Provider<AppInfoRepository>(create: (_) => AppInfoRepository(packageInfo)),
    ];
