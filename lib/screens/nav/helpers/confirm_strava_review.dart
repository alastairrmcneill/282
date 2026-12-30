import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/nav/helpers/report_review_failure.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';

/// Saves the selected matches and opens a post prefilled from the activity.
/// [selectMore] goes via the munro picker first.
void confirmStravaReview(BuildContext context, PendingActivityReview review, {required bool selectMore}) {
  final reviewState = context.read<StravaActivityReviewState>();
  final munroIds = review.matches
      .where((m) => reviewState.selectedMatchIds.contains(m.id))
      .map((m) => m.munroId)
      .toList();

  final startDate = review.activity.startDate;
  final createPostState = context.read<CreatePostState>()
    ..reset()
    ..markFromStravaReview();
  munroIds.forEach(createPostState.addMunro);
  createPostState
    ..setCompletionDate = DateUtils.dateOnly(startDate)
    ..setCompletionStartTime = TimeOfDay.fromDateTime(startDate)
    ..setCompletionDuration = review.activity.duration;

  if (selectMore) {
    final mainMunro = context.read<MunroState>().munroList.firstWhere((m) => m.id == munroIds.first);
    Navigator.of(context).pushNamed(SelectMunrosScreen.route, arguments: SelectMunrosScreenArgs(mainMunro: mainMunro));
  } else {
    Navigator.of(context).pushNamed(CreatePostScreen.route);
  }

  reportReviewFailure(
    ScaffoldMessenger.of(context),
    reviewState.finalizeReview(review: review, confirmedMatchIds: reviewState.selectedMatchIds),
  );
}
