import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/comments/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class LikesScreenArgs {
  final String postId;
  LikesScreenArgs({required this.postId});
}

class LikesScreen extends StatefulWidget {
  final String postId;
  const LikesScreen({super.key, required this.postId});
  static const String route = '/posts/likes';

  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> {
  late ScrollController _scrollController;
  @override
  void initState() {
    LikesState likesState = context.read<LikesState>();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels > 0 &&
          position.pixels >= position.maxScrollExtent - 200 &&
          likesState.status != LikesStatus.paginating) {
        likesState.paginatePostLikes();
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
    return Consumer<LikesState>(
      builder: (context, likesstate, child) {
        switch (likesstate.status) {
          case LikesStatus.loading:
            return _buildLoadingScreen();
          case LikesStatus.error:
            return Scaffold(
              appBar: AppBar(),
              body: CenterText(text: likesstate.error.message),
            );
          default:
            return _buildScreen(context, likesstate);
        }
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 30,
        itemBuilder: (context, index) => const ShimmerListTile(),
      ),
    );
  }

  Widget _buildScreen(BuildContext context, LikesState likesState) {
    LikesState likesState = context.watch<LikesState>();
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            CupertinoSliverRefreshControl(
              onRefresh: () async {
                context.read<AppHaptics>().light();
                await likesState.getPostLikes(postId: widget.postId, isRefresh: true);
              },
            ),
            SliverSafeArea(
              top: false,
              sliver: SliverList.builder(
                  itemCount: likesState.likes.length + 1,
                  itemBuilder: (context, index) {
                    if (index == likesState.likes.length) {
                      return likesState.status == LikesStatus.paginating
                          ? const PaginationLoader()
                          : const SizedBox.shrink();
                    }
                    final like = likesState.likes[index];
                    return LikeTile(like: like);
                  }),
            ),
          ],
        ),
      ),
    );
  }
}
