import 'package:two_eight_two/models/models.dart';

class PendingActivityReview {
  final StravaActivity activity;
  final List<MunroMatch> matches;

  PendingActivityReview({
    required this.activity,
    required this.matches,
  });
}

extension PendingActivityReviews on List<PendingActivityReview> {
  int get matchCount => fold(0, (sum, review) => sum + review.matches.length);
}
