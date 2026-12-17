import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/comments/screens/likes_screen.dart';
import 'package:two_eight_two/screens/comments/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key});
  static const String route = '/posts/comments';

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  late ScrollController _scrollController;
  @override
  void initState() {
    final commentsState = context.read<CommentsState>();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels > 0 &&
          position.pixels >= position.maxScrollExtent - 200 &&
          commentsState.status != CommentsStatus.paginating) {
        commentsState.paginatePostComments();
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
    return Consumer<CommentsState>(
      builder: (context, commentsState, child) {
        switch (commentsState.status) {
          case CommentsStatus.loading:
            return _buildLoadingScreen();
          case CommentsStatus.error:
            return Scaffold(
              appBar: AppBar(),
              body: CenterText(text: commentsState.error.message),
            );
          default:
            return _buildScreen(context, commentsState);
        }
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: ListView.builder(
                itemCount: 30,
                controller: _scrollController,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => ShimmerListTile(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScreen(BuildContext context, CommentsState commentsState) {
    CommentsState commentsState = context.watch<CommentsState>();

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: () async {
                      context.read<AppHaptics>().light();
                      await commentsState.getPostComments(isRefresh: true);
                    },
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        commentsState.post.imageUrlsMap.values
                                .expand((element) => element)
                                .toList()
                                .isEmpty
                            ? const SizedBox()
                            : SizedBox(
                                height: 150,
                                width: double.infinity,
                                child: AppCachedImage(
                                  imageUrl: commentsState
                                      .post.imageUrlsMap.values
                                      .expand((element) => element)
                                      .toList()[0],
                                ),
                              ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 5),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              commentsState.post.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              LikesScreen.route,
                              arguments: LikesScreenArgs(
                                  postId: commentsState.post.uid),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 5),
                            child: Row(
                              children: [
                                const Icon(Icons.favorite_rounded),
                                const SizedBox(width: 10),
                                Text(commentsState.post.likes == 1
                                    ? "${commentsState.post.likes} like"
                                    : "${commentsState.post.likes} likes"),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverList.builder(
                    itemCount: commentsState.comments.length + 1,
                    itemBuilder: (context, index) {
                      if (index == commentsState.comments.length) {
                        return commentsState.status == CommentsStatus.paginating
                            ? const PaginationLoader()
                            : const SizedBox.shrink();
                      }
                      return CommentTile(
                          comment: commentsState.comments[index]);
                    },
                  ),
                ],
              ),
            ),
            const CommentInputField(),
          ],
        ),
      ),
    );
  }
}
