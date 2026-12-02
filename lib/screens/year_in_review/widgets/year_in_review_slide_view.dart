import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_areas_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_challenge_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_community_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_empty_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_height_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_highlights_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_intro_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_months_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_social_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_summary_slide.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_summits_slide.dart';

class YearInReviewSlideView extends StatelessWidget {
  final YearInReviewSlide slide;

  const YearInReviewSlideView({super.key, required this.slide});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<YearInReviewState>();
    final user = context.read<UserState>().currentUser;
    final review = state.review!;

    return switch (slide) {
      YearInReviewSlide.empty => YearInReviewEmptySlide(year: review.year),
      YearInReviewSlide.intro => YearInReviewIntroSlide(year: review.year, firstName: user?.firstName),
      YearInReviewSlide.summits => YearInReviewSummitsSlide(review: review),
      YearInReviewSlide.height => YearInReviewHeightSlide(review: review),
      YearInReviewSlide.months => YearInReviewMonthsSlide(review: review),
      YearInReviewSlide.areas => YearInReviewAreasSlide(review: review),
      YearInReviewSlide.highlights => YearInReviewHighlightsSlide(review: review),
      YearInReviewSlide.challenge => YearInReviewChallengeSlide(review: review),
      YearInReviewSlide.social => YearInReviewSocialSlide(community: state.community!),
      YearInReviewSlide.community => YearInReviewCommunitySlide(
          community: state.community!,
          topMunro: state.communityTopMunro,
        ),
      YearInReviewSlide.summary => YearInReviewSummarySlide(review: review, displayName: user?.displayName),
    };
  }
}
