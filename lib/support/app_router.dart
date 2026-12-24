import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';
import 'package:two_eight_two/screens/comments/screens/screens.dart';
import 'package:two_eight_two/screens/explore/screens/screens.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/settings/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';
import '../screens/screens.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case HomeScreen.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 0),
          settings: settings,
        );
      case ExploreTab.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 0),
          settings: settings,
        );
      case FeedTab.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 1),
          settings: settings,
        );
      case GroupFilterTab.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 2),
          settings: settings,
        );
      case SavedTab.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 3),
          settings: settings,
        );
      case ProfileTab.route:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 4),
          settings: settings,
        );
      case AuthHomeScreen.route:
        final args = settings.arguments as AuthHomeScreenArgs?;
        return MaterialPageRoute(
          builder: (_) => AuthHomeScreen(gateSource: args?.gateSource),
          settings: settings,
        );
      case OnboardingScreen.route:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
          settings: settings,
        );

      case AchievementDetailScreen.route:
        final args = settings.arguments as AchievementDetailsScreenArgs;
        return MaterialPageRoute(
          builder: (_) => AchievementDetailScreen(args: args),
          settings: settings,
        );
      case AchievementListScreen.route:
        return MaterialPageRoute(
          builder: (_) => const AchievementListScreen(),
          settings: settings,
        );
      case LoginScreen.route:
        final args = settings.arguments as LoginScreenArgs;
        return MaterialPageRoute(
          builder: (_) => LoginScreen(
            fromOnboarding: args.fromOnboarding,
            gateSource: args.gateSource,
            onSuccess: args.onSuccess,
          ),
          settings: settings,
        );
      case EditReviewScreen.route:
        return MaterialPageRoute(
          builder: (_) => const EditReviewScreen(),
          settings: settings,
        );
      case ReportScreen.route:
        return MaterialPageRoute(
          builder: (_) => ReportScreen(),
          settings: settings,
        );
      case MunroScreen.route:
        final args = settings.arguments as MunroScreenArgs;
        return MaterialPageRoute(
          builder: (context) => MultiProvider(
            providers: [
              ChangeNotifierProvider<MunroDetailState>(
                create: (ctx) => MunroDetailState(
                  ctx.read<MunroPicturesRepository>(),
                  ctx.read<ReviewsRepository>(),
                  ctx.read<UserState>(),
                  ctx.read<Logger>(),
                )..init(args.munro),
              ),
              ChangeNotifierProvider<PhotoGalleryState<MunroPicture>>(
                create: (ctx) => PhotoGalleryState<MunroPicture>(
                  ctx.read<UserState>(),
                  ctx.read<Logger>(),
                  ({required offset, required count, required excludedAuthorIds}) {
                    return ctx.read<MunroPicturesRepository>().readMunroPictures(
                      munroId: args.munro.id,
                      excludedAuthorIds: excludedAuthorIds,
                      offset: offset,
                      count: count,
                    );
                  },
                )..loadInitital(),
              ),
            ],
            child: MunroScreen(heroTag: args.heroTag),
          ),
          settings: settings,
        );

      case ProfileScreen.route:
        final args = settings.arguments as ProfileScreenArgs;

        return MaterialPageRoute(
          builder: (context) {
            return MultiProvider(
              providers: [
                ChangeNotifierProvider<ProfileState>(
                  create: (ctx) => ProfileState(
                    ctx.read<ProfileRepository>(),
                    ctx.read<MunroPicturesRepository>(),
                    ctx.read<PostsRepository>(),
                    ctx.read<UserState>(),
                    ctx.read<UserLikeState>(),
                    ctx.read<MunroCompletionsRepository>(),
                    ctx.read<Logger>(),
                  )..loadProfileFromUserId(userId: args.userId),
                ),
                ChangeNotifierProvider<PhotoGalleryState<MunroPicture>>(
                  create: (ctx) => PhotoGalleryState<MunroPicture>(
                    ctx.read<UserState>(),
                    ctx.read<Logger>(),
                    ({required offset, required count, required excludedAuthorIds}) {
                      return ctx.read<MunroPicturesRepository>().readProfilePictures(
                        profileId: args.userId,
                        excludedAuthorIds: excludedAuthorIds,
                        offset: offset,
                        count: count,
                      );
                    },
                  )..loadInitital(),
                ),
              ],
              child: ProfileScreen(userId: args.userId),
            );
          },
          settings: settings,
        );

      case FollowersFollowingScreen.route:
        final args = settings.arguments as FollowersFollowingScreenArgs;

        return MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider<FollowersListState>(
              create: (ctx) => FollowersListState(
                ctx.read<FollowersRepository>(),
                ctx.read<UserState>(),
                ctx.read<Logger>(),
              )..loadInitialFollowersAndFollowing(userId: args.userId),
              child: FollowersFollowingScreen(
                userId: args.userId,
              ),
            );
          },
          settings: settings,
        );

      case LikesScreen.route:
        final args = settings.arguments as LikesScreenArgs;

        return MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider(
              create: (ctx) => LikesState(
                ctx.read<LikesRepository>(),
                ctx.read<UserState>(),
                ctx.read<Logger>(),
              )..getPostLikes(postId: args.postId),
              child: LikesScreen(postId: args.postId),
            );
          },
          settings: settings,
        );

      case UserSearchScreen.route:
        return MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider<UserSearchState>(
              create: (ctx) => UserSearchState(
                ctx.read<UserRepository>(),
                ctx.read<UserState>(),
                ctx.read<Analytics>(),
                ctx.read<Logger>(),
              )..clearSearch(),
              child: const UserSearchScreen(),
            );
          },
          settings: settings,
        );

      case InAppOnboardingScreen.route:
        final args = settings.arguments as InAppOnboardingScreenArgs;

        return MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider<InAppOnboardingState>(
              create: (ctx) => InAppOnboardingState(
                ctx.read<UserState>(),
                ctx.read<MunroCompletionState>(),
                ctx.read<BulkMunroUpdateState>(),
                ctx.read<MunroState>(),
                ctx.read<Analytics>(),
                ctx.read<Logger>(),
              ),
              child: InAppOnboardingScreen(args: args),
            );
          },
          settings: settings,
        );

      case CommentsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const CommentsScreen(),
          settings: settings,
        );
      case NotificationsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );
      case ForgotPasswordScreen.route:
        return MaterialPageRoute(
          builder: (_) => ForgotPasswordScreen(),
          settings: settings,
        );
      case SignUpScreen.route:
        final args = settings.arguments as SignUpScreenArgs;
        return MaterialPageRoute(
          builder: (_) => SignUpScreen(
            fromOnboarding: args.fromOnboarding,
            gateSource: args.gateSource,
            onSuccess: args.onSuccess,
          ),
          settings: settings,
        );
      case BulkMunroUpdateScreen.route:
        return MaterialPageRoute(
          builder: (_) => const BulkMunroUpdateScreen(),
          settings: settings,
        );
      case OnboardingBulkLogScreen.route:
        final bulkLogArgs = settings.arguments as OnboardingBulkLogScreenArgs?;
        return MaterialPageRoute(
          builder: (_) => OnboardingBulkLogScreen(alreadyAuthenticated: bulkLogArgs?.alreadyAuthenticated ?? false),
          settings: settings,
        );
      case OnboardingSignInPromptScreen.route:
        return MaterialPageRoute(
          builder: (_) => const OnboardingSignInPromptScreen(),
          settings: settings,
        );
      case OnboardingNotificationsScreen.route:
        final notificationsArgs = settings.arguments as OnboardingNotificationsScreenArgs?;
        return MaterialPageRoute(
          builder: (_) => OnboardingNotificationsScreen(
            fromInAppOnboarding: notificationsArgs?.fromInAppOnboarding ?? false,
            branch: notificationsArgs?.branch ?? 'yes',
          ),
          settings: settings,
        );

      case CreatePostScreen.route:
        return MaterialPageRoute(
          builder: (_) => CreatePostScreen(),
          settings: settings,
        );
      case CreateReviewsScreen.route:
        return MaterialPageRoute(
          builder: (_) => CreateReviewsScreen(),
          settings: settings,
        );
      case EditProfileScreen.route:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
          settings: settings,
        );

      case FilterScreen.route:
        return MaterialPageRoute(
          builder: (_) => const FilterScreen(),
          settings: settings,
        );
      case MunroMapScreen.route:
        final args = settings.arguments as MunroMapScreenArgs;
        return MaterialPageRoute(
          builder: (_) => MunroMapScreen(munro: args.munro),
          settings: settings,
        );
      case MunroSummitsScreen.route:
        final args = settings.arguments as MunroSummitsScreenArgs;
        return MaterialPageRoute(
          builder: (_) => MunroSummitsScreen(munro: args.munro),
          settings: settings,
        );
      case MunroChallengeListScreen.route:
        return MaterialPageRoute(
          builder: (_) => const MunroChallengeListScreen(),
          settings: settings,
        );
      case CreateMunroChallengeScreen.route:
        return MaterialPageRoute(
          builder: (_) => CreateMunroChallengeScreen(),
          settings: settings,
        );
      case MunroChallengeDetailScreen.route:
        return MaterialPageRoute(
          builder: (_) => const MunroChallengeDetailScreen(),
          settings: settings,
        );

      case MunrosCompletedScreen.route:
        final args = settings.arguments as MunrosCompletedScreenArgs;
        return MaterialPageRoute(
          builder: (_) => MunrosCompletedScreen(
            munroCompletions: args.munroCompletions,
            isCurrentUser: args.isCurrentUser,
          ),
          settings: settings,
        );

      case SettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      case ConnectionsSettingsScreen.route:
        return MaterialPageRoute(
          builder: (context) {
            context.read<StravaState>().getStravaConnectionStatus(
              userId: context.read<UserState>().currentUser?.uid ?? '',
            );
            return const ConnectionsSettingsScreen();
          },
          settings: settings,
        );

      case NotificationSettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const NotificationSettingsScreen(),
          settings: settings,
        );
      case PrivacySettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => PrivacySettingsScreen(),
          settings: settings,
        );
      case UnitsSettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const UnitsSettingsScreen(),
          settings: settings,
        );
      case AppearanceSettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const AppearanceSettingsScreen(),
          settings: settings,
        );
      case MapStyleSettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const MapStyleSettingsScreen(),
          settings: settings,
        );
      case SplashScreen.route:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case WhatsNewScreen.route:
        return MaterialPageRoute(
          builder: (_) => const WhatsNewScreen(),
          settings: settings,
        );
      case FullScreenPhotoViewer.route:
        final args = settings.arguments as FullScreenPhotoViewerArgs;
        return PageRouteBuilder(
          settings: settings,
          opaque: false,
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (_, _, _) => FullScreenPhotoViewer(args: args),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
        );
      case SelectMunrosScreen.route:
        final args = settings.arguments as SelectMunrosScreenArgs;
        return MaterialPageRoute(
          builder: (_) => SelectMunrosScreen(mainMunro: args.mainMunro),
          settings: settings,
        );

      case FoundOnStravaScreen.route:
        return MaterialPageRoute(
          builder: (_) => const FoundOnStravaScreen(),
          settings: settings,
        );

      case StravaConnectedScreen.route:
        return MaterialPageRoute(
          builder: (_) => const StravaConnectedScreen(),
          settings: settings,
        );

      case OnboardingStravaConnectedScreen.route:
        return MaterialPageRoute(
          builder: (_) => const OnboardingStravaConnectedScreen(),
          settings: settings,
        );

      case StravaScanningScreen.route:
        final args = settings.arguments as StravaScanningScreenArgs?;
        return MaterialPageRoute(
          builder: (_) => StravaScanningScreen(fromOnboarding: args?.fromOnboarding ?? false),
          settings: settings,
        );

      case YearInReviewScreen.route:
        final args = settings.arguments as YearInReviewScreenArgs;
        return MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider<YearInReviewState>(
              create: (ctx) => YearInReviewState(
                ctx.read<YearInReviewRepository>(),
                ctx.read<MunroCompletionState>(),
                ctx.read<MunroState>(),
                ctx.read<AchievementsState>(),
                ctx.read<Logger>(),
              )..load(args.year),
              child: YearInReviewScreen(source: args.source),
            );
          },
          settings: settings,
        );

      case HapticsSettingsScreen.route:
        return MaterialPageRoute(
          builder: (_) => const HapticsSettingsScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(startingIndex: 0),
          settings: settings,
        );
    }
  }
}
