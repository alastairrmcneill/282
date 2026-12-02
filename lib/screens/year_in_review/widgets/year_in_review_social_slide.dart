import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_compact_stat_tile.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_likes_hero.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';

class YearInReviewSocialSlide extends StatelessWidget {
  final YearInReviewCommunity community;

  const YearInReviewSocialSlide({super.key, required this.community});

  @override
  Widget build(BuildContext context) {
    final hasLikes = community.likesReceived > 0;

    return YearInReviewSlideLayout(
      eyebrow: 'Sharing the journey',
      title: 'You and the 282 community',
      hero: hasLikes ? YearInReviewLikesHero(likes: community.likesReceived) : null,
      caption: hasLikes
          ? 'Your posts picked up ${community.likesReceived} likes from fellow baggers. '
              'Thanks for sharing your days out with everyone.'
          : 'Thanks for sharing your days out with everyone.',
      child: YearInReviewStatGrid(
        tiles: [
          YearInReviewCompactStatTile(value: '${community.postsCount}', label: 'Posts'),
          YearInReviewCompactStatTile(value: '${community.photosCount}', label: 'Photos'),
          YearInReviewCompactStatTile(
            value: '${community.likesReceived}',
            label: 'Likes received',
          ),
          YearInReviewCompactStatTile(
            value: '${community.commentsReceived}',
            label: 'Comments received',
          ),
          YearInReviewCompactStatTile(
            value: '${community.newFollowers}',
            label: 'New followers',
          ),
          YearInReviewCompactStatTile(
            value: '${community.reviewsCount}',
            label: 'Reviews written',
          ),
        ],
      ),
    );
  }
}
