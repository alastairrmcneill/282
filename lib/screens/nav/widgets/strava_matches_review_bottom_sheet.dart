import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/nav/helpers/confirm_strava_review.dart';
import 'package:two_eight_two/screens/nav/helpers/report_review_failure.dart';
import 'package:two_eight_two/screens/nav/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaMatchesReviewBottomSheet extends StatelessWidget {
  final PendingActivityReview review;
  final VoidCallback onSubmit;
  const StravaMatchesReviewBottomSheet({
    super.key,
    required this.review,
    required this.onSubmit,
  });

  static Future<void> show(BuildContext context) async {
    final state = context.read<StravaActivityReviewState>();
    final review = state.pendingReviews.first;
    state.startReviewing(review);

    final analytics = context.read<Analytics>();
    bool confirmed = false;
    final messenger = ScaffoldMessenger.of(context);
    await showAppBottomSheet(
      context: context,
      builder: (context) => StravaMatchesReviewBottomSheet(
        review: review,
        onSubmit: () => confirmed = true,
      ),
    );

    if (!confirmed) {
      _trackResponse(analytics, AnalyticsResponse.dismiss);
      await reportReviewFailure(messenger, state.finalizeReview(review: review, confirmedMatchIds: {}));
    }
  }

  static void _trackResponse(Analytics analytics, String response, [int? selected]) {
    analytics.track(
      AnalyticsEvent.dialogResponse,
      props: {
        AnalyticsProp.dialogName: AnalyticsDialog.stravaReviewActivity,
        AnalyticsProp.sheetType: 'single',
        AnalyticsProp.response: response,
        AnalyticsProp.selectedMunroCount: ?selected,
      },
    );
  }

  void _confirm(BuildContext context, {required bool selectMore}) {
    onSubmit();
    _trackResponse(
      context.read<Analytics>(),
      selectMore ? AnalyticsResponse.addMissed : AnalyticsResponse.addToMap,
      context.read<StravaActivityReviewState>().selectedMatchIds.length,
    );
    Navigator.of(context).pop();
    confirmStravaReview(context, review, selectMore: selectMore);
  }

  @override
  Widget build(BuildContext context) {
    final stravaActivityReviewState = context.watch<StravaActivityReviewState>();
    final nothingSelected = stravaActivityReviewState.selectedMatchIds.isEmpty;
    return AppBottomSheet(
      children: [
        StravaMatchesReviewBottomSheetHeader(activity: review.activity),
        Align(
          alignment: Alignment.centerLeft,
          child: ViewOnStravaLink(url: review.activity.stravaUrl),
        ),
        const SizedBox(height: 8),
        StravaMatchesReviewBottomSheetTitle(review: review),
        const SizedBox(height: 8),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 20),
            children: review.matches.map((match) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: StravaReviewMunroTile(munroMatch: match),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        CtaButton(
          disabled: nothingSelected,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(PhosphorIconsBold.check, size: 16),
              const SizedBox(width: 10),
              const Text('Add to my map'),
            ],
          ),
          onPressed: () => _confirm(context, selectMore: false),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton(
              child: Text('Add one we missed', style: TextStyle(color: context.colors.textMuted)),
              onPressed: nothingSelected ? null : () => _confirm(context, selectMore: true),
            ),
            TextButton(
              child: Text('Dismiss', style: TextStyle(color: context.colors.textMuted)),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const PoweredByStravaLogo(),
        const SizedBox(height: 16),
      ],
    );
  }
}
