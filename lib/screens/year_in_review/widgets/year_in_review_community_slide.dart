import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_highlight_row.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_layout.dart';

class YearInReviewCommunitySlide extends StatelessWidget {
  final YearInReviewCommunity community;
  final Munro? topMunro;

  const YearInReviewCommunitySlide({
    super.key,
    required this.community,
    this.topMunro,
  });

  String get _title {
    final topPercent = 100 - community.percentile;
    if (community.percentile >= 50) return 'Top ${topPercent.clamp(1, 50)}% of baggers';
    return 'Every summit counts';
  }

  @override
  Widget build(BuildContext context) {
    return YearInReviewSlideLayout(
      eyebrow: 'How you compare',
      title: _title,
      caption: 'You logged more summits than ${community.percentile}% of the '
          '${community.communityClimbers.thousandsSeparator()} people who bagged a munro on 282 in ${community.year}.',
      child: Column(
        children: [
          YearInReviewHighlightRow(
            icon: PhosphorIconsBold.usersThree,
            label: 'Community summits in ${community.year}',
            title: community.communitySummits.thousandsSeparator(),
          ),
          if (topMunro != null)
            YearInReviewHighlightRow(
              icon: PhosphorIconsBold.crown,
              label: 'Most climbed munro of the year',
              title: topMunro!.name,
              subtitle: topMunro!.area,
            ),
        ],
      ),
    );
  }
}
