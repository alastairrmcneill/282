// ignore_for_file: use_build_context_synchronously
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/nav/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/app_route_observer.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class HomeScreen extends StatefulWidget {
  final int? startingIndex;
  const HomeScreen({super.key, this.startingIndex = 0});

  static const String route = '/home';

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final GlobalKey _bottomNavigationKey = GlobalKey();
  late int _currentIndex;
  final Set<int> visitedTabs = {};
  String? _sessionUid;
  final Map<int, ScrollController> _scrollControllers = {
    for (final index in [1, 2, 3, 4]) index: ScrollController(),
  };

  static const _tabs = [
    (
      label: 'Explore',
      regular: PhosphorIconsRegular.mountains,
      fill: PhosphorIconsFill.mountains,
    ),
    (
      label: 'Feed',
      regular: PhosphorIconsRegular.newspaperClipping,
      fill: PhosphorIconsFill.newspaperClipping,
    ),
    (
      label: 'Groups',
      regular: PhosphorIconsRegular.usersThree,
      fill: PhosphorIconsFill.usersThree,
    ),
    (
      label: 'Saved',
      regular: PhosphorIconsRegular.bookmarkSimple,
      fill: PhosphorIconsFill.bookmarkSimple,
    ),
    (
      label: 'Profile',
      regular: PhosphorIconsRegular.user,
      fill: PhosphorIconsFill.user,
    ),
  ];

  final List<Widget> _screens = [
    const ExploreTab(),
    const FeedTab(),
    const GroupFilterTab(),
    const SavedTab(),
    const ProfileTab(),
  ];

  void switchTab(int index) => setState(() {
    _currentIndex = index;
    visitedTabs.add(index);
    context.read<AppRouteObserver>().updateCurrentScreen(currentTabRoute);
  });

  @override
  void initState() {
    _currentIndex = widget.startingIndex!;
    visitedTabs.add(_currentIndex);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final layoutState = context.read<LayoutState>();

      _loadData();
      final renderBox = _bottomNavigationKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        setState(() {
          layoutState.setBottomNavBarHeight = renderBox.size.height;
        });
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _scrollControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _scrollToTop(int index) {
    final controller = _scrollControllers[index];
    if (controller == null) return;
    final motion = context.motion;
    for (final position in controller.positions) {
      position.animateTo(0, duration: motion.slow, curve: motion.standard);
    }
  }

  Widget _tabBody(int index) {
    final controller = _scrollControllers[index];
    if (controller == null) return _screens[index];
    return PrimaryScrollController(controller: controller, child: _screens[index]);
  }

  void _syncSession(String? uid) {
    if (_sessionUid == uid) return;
    _sessionUid = uid;
    visitedTabs
      ..clear()
      ..add(_currentIndex);
  }

  Future _loadData() async {
    final achievementsState = context.read<AchievementsState>();
    final currentUserFollowerState = context.read<CurrentUserFollowerState>();
    final globalCompletionState = context.read<GlobalCompletionState>();

    await achievementsState.getUserAchievements();
    await currentUserFollowerState.loadInitial();
    await globalCompletionState.fetchGlobalCompletionCount();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserState>(
      builder: (context, userState, child) {
        switch (userState.status) {
          case UserStatus.loading:
            return const SplashScreen();
          case UserStatus.error:
            return Scaffold(
              body: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CenterText(text: userState.error.message),
                  ElevatedButton(
                    onPressed: () async {
                      context.read<AppHaptics>().success();
                      await context.read<AuthState>().signOut().then((_) {
                        context.read<MunroCompletionState>().reset();
                      });
                    },
                    child: const Text('Sign Out'),
                  ),
                ],
              ),
            );
          default:
            return _buildScreen(context, userState);
        }
      },
    );
  }

  String get currentTabRoute {
    switch (_currentIndex) {
      case 0:
        return ExploreTab.route;
      case 1:
        return FeedTab.route;
      case 2:
        return GroupFilterTab.route;
      case 3:
        return SavedTab.route;
      case 4:
        return ProfileTab.route;
      default:
        return HomeScreen.route;
    }
  }

  Widget _buildScreen(BuildContext context, UserState userState) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < _screens.length; i++) visitedTabs.contains(i) ? _tabBody(i) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        key: _bottomNavigationKey,
        onTap: (value) {
          final userId = context.read<AuthRepository>().currentUserId;

          if (value == _currentIndex) {
            if (value != 0) {
              context.read<AppHaptics>().light();
              _scrollToTop(value);
            }
            return;
          }

          context.read<AppHaptics>().selection();

          if (value != 0) {
            if (userId == null) {
              Navigator.of(context).pushNamed(
                AuthHomeScreen.route,
                arguments: const AuthHomeScreenArgs(gateSource: 'home_nav_tab'),
              );
              return;
            }
          }

          _syncSession(userId);

          if (value == 0) {
            context.read<GlobalCompletionState>().fetchGlobalCompletionCount();
          }

          if (value == 1) {
            final feedState = context.read<FeedState>();
            final notificationsState = context.read<NotificationsState>();
            feedState.getGlobalFeed(isRefresh: feedState.globalStatus == FeedStatus.loaded);
            feedState.getFriendsFeed(isRefresh: feedState.friendsStatus == FeedStatus.loaded);
            notificationsState.getUserNotifications(isRefresh: notificationsState.status == NotificationsStatus.loaded);
          }

          if (value == 3) {
            final savedListState = context.read<SavedListState>();
            savedListState.readUserSavedLists(isRefresh: savedListState.status == SavedListStatus.loaded);
          }

          if (value == 0) {
            final munroState = context.read<MunroState>();
            munroState.setSelectedMunroId = null;
          }

          setState(() {
            _currentIndex = value;
            visitedTabs.add(value);
          });
          context.read<AppRouteObserver>().updateCurrentScreen(currentTabRoute);

          if (userId != null) {
            final thisYearMunroChallenge = context.read<AchievementsState>().achievements.where(
              (achievement) =>
                  achievement.type == AchievementTypes.annualGoal &&
                  achievement.criteriaValue == DateTime.now().year.toString(),
            );

            if (thisYearMunroChallenge.isEmpty) return;

            final achievement = thisYearMunroChallenge.first;
            if (achievement.annualTarget == null || achievement.annualTarget == 0) {
              final appFlags = context.read<AppFlagsRepository>();
              final key = '${achievement.userId}-${achievement.achievementId}';
              if (!appFlags.hasShownAnnualChallengeDialog(key)) {
                context.read<OverlayIntentState>().enqueue(AnnualMunroChallengeDialogIntent(achievement: achievement));
              }
            }
          }
        },
        currentIndex: _currentIndex,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        selectedFontSize: 13,
        unselectedFontSize: 13,
        items: [
          for (final (index, tab) in _tabs.indexed)
            BottomNavigationBarItem(
              icon: NavTabIcon(
                regular: tab.regular,
                fill: tab.fill,
                isSelected: index == _currentIndex,
              ),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
