import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class PostHeader extends StatelessWidget {
  final Post post;
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;

  const PostHeader({
    super.key,
    required this.post,
    required this.onEdit,
    required this.onDelete,
  });

  void _showActionsDialog(BuildContext context) {
    final userState = context.read<UserState>();
    final isOwner = post.authorId == userState.currentUser?.uid;

    final items = isOwner
        ? [
            ActionMenuItems(
              title: 'Edit',
              onPressed: () async {
                await onEdit.call();
              },
            ),
            ActionMenuItems(
              title: 'Delete',
              isDestructive: true,
              onPressed: () async {
                await onDelete.call();
              },
            ),
          ]
        : [
            ActionMenuItems(
              title: 'Report',
              onPressed: () {
                final reportState = context.read<ReportState>();
                reportState.setContentId = post.uid;
                reportState.setType = "post";
                Navigator.of(context).pushNamed(ReportScreen.route);
              },
            ),
          ];
    showActionSheet(context, items);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: CircularProfilePicture(
                  radius: 20,
                  profilePictureURL: post.authorProfilePictureURL,
                  profileUid: post.authorId,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          ProfileScreen.route,
                          arguments: ProfileScreenArgs(userId: post.authorId),
                        );
                      },
                      child: Text(
                        post.authorDisplayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Climbed ${post.includedMunroIds.length == 1 ? "a munro" : "${post.includedMunroIds.length} munros"} • ${post.dateTimeCreated.timeAgoShort()}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.colors.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${post.munroCountAtPostDateTime}/282 munros',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.colors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 32,
          height: 32,
          child: IconButton(
            padding: EdgeInsets.all(0),
            icon: Icon(
              PhosphorIconsBold.dotsThreeVertical,
              color: context.colors.textMuted,
              semanticLabel: 'Post options',
            ),
            onPressed: () => _showActionsDialog(context),
          ),
        )
      ],
    );
  }
}
