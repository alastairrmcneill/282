import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/munro/widgets/reviews/star_rating_row.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class ReviewListTile extends StatelessWidget {
  final Review review;
  const ReviewListTile({super.key, required this.review});

  void _showActionsDialog(BuildContext context) {
    final userState = context.read<UserState>();
    final createReviewState = context.read<CreateReviewState>();
    final isOwner = review.authorId == userState.currentUser?.uid;

    final items = isOwner
        ? [
            ActionMenuItems(
              title: 'Edit',
              onPressed: () {
                createReviewState.reset();
                createReviewState.loadReview = review;
                Navigator.of(context).pushNamed(EditReviewScreen.route);
              },
            ),
            ActionMenuItems(
              title: 'Delete',
              isDestructive: true,
              onPressed: () {
                context.read<ReviewsState>().deleteReview(review: review);
              },
            ),
          ]
        : [
            ActionMenuItems(
              title: 'Report',
              onPressed: () {
                final reportState = context.read<ReportState>();
                reportState.setContentId = review.uid ?? "";
                reportState.setType = "review";
                Navigator.of(context).pushNamed(ReportScreen.route);
              },
            ),
          ];
    showActionSheet(context, items);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: () => _showActionsDialog(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircularProfilePicture(
              radius: 15,
              profilePictureURL: review.authorProfilePictureURL,
              profileUid: review.authorId,
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: Container(
                color: Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            review.authorDisplayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          review.dateTime.timeAgoShort(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
                        )
                      ],
                    ),
                    const SizedBox(height: 8),
                    StarRatingRow(rating: review.rating),
                    const SizedBox(height: 8),
                    Text(
                      review.text,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: context.colors.textMuted, height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
