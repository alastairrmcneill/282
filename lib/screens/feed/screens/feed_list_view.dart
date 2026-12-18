import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSliverRefreshControl;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/feed/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class FeedListView extends StatefulWidget {
  final List<Post> posts;
  final FeedStatus status;
  final Error error;
  final VoidCallback paginate;
  final RefreshCallback refreshPosts;
  final Widget? headerWidget;
  final Widget? emptyList;
  const FeedListView({
    super.key,
    required this.posts,
    required this.status,
    required this.error,
    required this.paginate,
    required this.refreshPosts,
    this.headerWidget,
    this.emptyList,
  });
  static const String route = '/feed/list';

  @override
  State<FeedListView> createState() => _FeedListViewState();
}

class _FeedListViewState extends State<FeedListView> {
  bool _blockScrolling = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.status == FeedStatus.error) {
      return CenterText(text: widget.error.message);
    }

    return LoadingSwitcher(
      isLoading: widget.status == FeedStatus.loading || widget.status == FeedStatus.initial,
      skeleton: _buildLoadingScreen(context),
      builder: (context) => _buildScreen(context),
    );
  }

  Widget _buildLoadingScreen(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) => const ShimmerPostTile(),
    );
  }

  Widget _buildScreen(BuildContext context) {
    UserLikeState userLikeState = context.read<UserLikeState>();
    FeedState feedState = context.read<FeedState>();
    const postsFromEndToPaginate = 2;

    if (widget.posts.isEmpty) {
      return widget.emptyList ??
          Padding(
            padding: EdgeInsets.all(15),
            child: CenterText(
              text:
                  "There are no posts to show. Get out into the hills with your friends and start making some memories!",
            ),
          );
    }

    return NotificationListener<PinchZoomNotification>(
      onNotification: (notification) {
        setState(() {
          _blockScrolling = notification.isZooming;
        });
        return true;
      },
      child: CustomScrollView(
        physics: _blockScrolling
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          CupertinoSliverRefreshControl(
            onRefresh: () async {
              context.read<AppHaptics>().light();
              await widget.refreshPosts();
            },
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverList.builder(
              itemCount: widget.posts.length + 2,
              itemBuilder: (context, index) {
                // Header widget
                if (index == 0) {
                  return widget.headerWidget ?? const SizedBox.shrink();
                }

                // Loading indicator at the bottom
                if (index == widget.posts.length + 1) {
                  return widget.status == FeedStatus.paginating ? const PaginationLoader() : const SizedBox.shrink();
                }

                // Post items
                final postIndex = index - 1;
                final post = widget.posts[postIndex];

                // Trigger pagination when reaching 2 posts from the end
                if (postIndex >= widget.posts.length - postsFromEndToPaginate &&
                    widget.status != FeedStatus.paginating) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    widget.paginate();
                  });
                }
                return PostWidget(
                  post: post,
                  inFeed: true,
                  onEdit: () async {
                    final createPostState = context.read<CreatePostState>();
                    final settingsState = context.read<SettingsState>();

                    createPostState.reset();
                    createPostState.loadPost = post;
                    createPostState.setPostPrivacy = settingsState.defaultPostVisibility;

                    final result = await Navigator.of(context).pushNamed(
                      CreatePostScreen.route,
                    );

                    if (result is Post) {
                      context.read<FeedState>().updatePost(result);
                    }
                  },
                  onDelete: () async {
                    final createPostState = context.read<CreatePostState>();
                    await createPostState.deletePost(post: post);

                    context.read<FeedState>().removePost(post);
                  },
                  onLikeTap: () async {
                    if (userLikeState.likedPosts.contains(post.uid)) {
                      userLikeState.unLikePost(
                        post: post,
                        onPostUpdated: feedState.updatePost,
                      );
                    } else {
                      userLikeState.likePost(
                        post: post,
                        onPostUpdated: feedState.updatePost,
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
