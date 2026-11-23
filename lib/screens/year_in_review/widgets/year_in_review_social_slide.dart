import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_tile.dart';

class YearInReviewSocialSlide extends StatelessWidget {
  final YearInReviewCommunity community;

  const YearInReviewSocialSlide({super.key, required this.community});

  @override
  Widget build(BuildContext context) {
    return YearInReviewSlideLayout(
      eyebrow: 'Sharing the journey',
      title: 'You and the 282 community',
      caption: community.likesReceived > 0
          ? 'Your posts picked up ${community.likesReceived} likes from fellow baggers.'
          : 'Thanks for sharing your days out with everyone.',
      child: YearInReviewStatGrid(
        tiles: [
          YearInReviewStatTile(icon: PhosphorIconsBold.article, value: '${community.postsCount}', label: 'Posts'),
          YearInReviewStatTile(icon: PhosphorIconsBold.camera, value: '${community.photosCount}', label: 'Photos'),
          YearInReviewStatTile(
              icon: PhosphorIconsBold.heart, value: '${community.likesReceived}', label: 'Likes received'),
          YearInReviewStatTile(
            icon: PhosphorIconsBold.chatCircle,
            value: '${community.commentsReceived}',
            label: 'Comments received',
          ),
          YearInReviewStatTile(
              icon: PhosphorIconsBold.userPlus, value: '${community.newFollowers}', label: 'New followers'),
          YearInReviewStatTile(
              icon: PhosphorIconsBold.star, value: '${community.reviewsCount}', label: 'Reviews written'),
        ],
      ),
    );
  }
}
