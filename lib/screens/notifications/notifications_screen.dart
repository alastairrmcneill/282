import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifications/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  static const String route = '/notifications';
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late ScrollController _scrollController;
  @override
  void initState() {
    final notificationsState = context.read<NotificationsState>();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset >= _scrollController.position.maxScrollExtent &&
          !_scrollController.position.outOfRange &&
          notificationsState.status != NotificationsStatus.paginating) {
        notificationsState.paginateUserNotifications();
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationsState>(
      builder: (context, notificationsState, child) {
        switch (notificationsState.status) {
          case NotificationsStatus.loading:
            return _buildLoadingScreen();
          case NotificationsStatus.error:
            return Scaffold(
              appBar: AppBar(),
              body: CenterText(text: notificationsState.error.message),
            );
          default:
            return _buildScreen(context, notificationsState);
        }
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 30,
        itemBuilder: (context, index) => const ShimmerListTile(),
      ),
    );
  }

  Widget _buildScreen(BuildContext context, NotificationsState notificationsState) {
    return PopScope(
      onPopInvoked: (didPop) {
        notificationsState.markAllNotificationsAsRead();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
        ),
        body: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: () async {
                context.read<AppHaptics>().light();
                await notificationsState.getUserNotifications(isRefresh: true);
              },
            ),
            if (notificationsState.notifications.isEmpty)
              const SliverFillRemaining(hasScrollBody: false, child: EmptyNotificationsList())
            else
              SliverList.separated(
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemCount: notificationsState.notifications.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    int unreadCount = notificationsState.notifications.where((notif) => !notif.read).length;
                    return UnreadNotificatiosWidget(count: unreadCount);
                  }
                  if (index == notificationsState.notifications.length + 1) {
                    return notificationsState.status == NotificationsStatus.paginating
                        ? const PaginationLoader()
                        : const SizedBox.shrink();
                  }
                  final notification = notificationsState.notifications[index - 1];
                  return NotificationTile(notification: notification);
                },
              ),
          ],
        ),
      ),
    );
  }
}
