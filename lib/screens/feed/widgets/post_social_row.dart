import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/feed/widgets/widgets.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class PostSocialRow extends StatelessWidget {
  final Post post;
  final Future<void> Function() onLikeTap;

  const PostSocialRow({super.key, required this.post, required this.onLikeTap});

  @override
  Widget build(BuildContext context) {
    final commentsState = context.read<CommentsState>();
    final userLikeState = context.watch<UserLikeState>();
    return Row(
      children: [
        LikeButton(
          isLiked: userLikeState.likedPosts.contains(post.uid),
          onTap: onLikeTap,
        ),
        SizedBox(
          width: 40,
          child: post.likes > 0
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedFlipCounter(
                    duration: context.motion.base,
                    value: post.likes,
                    textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
                    padding: EdgeInsets.zero,
                  ),
                )
              : null,
        ),
        GestureDetector(
          onTap: () {
            context.read<AppHaptics>().selection();
            commentsState.reset();
            commentsState.setPostId = post.uid;
            commentsState.getPostComments();
            Navigator.of(context).pushNamed(CommentsScreen.route);
          },
          child: Container(
            color: Colors.transparent,
            width: 22,
            height: 32,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Icon(PhosphorIconsRegular.chatCircle, size: 20),
            ),
          ),
        ),
        if (post.comments > 0)
          Text(
            post.comments.toString(),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
      ],
    );
  }
}
