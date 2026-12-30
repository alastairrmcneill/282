import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/nav/helpers/report_review_failure.dart';
import 'package:two_eight_two/screens/nav/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaMatchesSummaryBottomSheet extends StatelessWidget {
  final List<PendingActivityReview> reviews;
  final VoidCallback onSubmit;
  const StravaMatchesSummaryBottomSheet({
    super.key,
    required this.reviews,
    required this.onSubmit,
  });

  static Future<void> show(BuildContext context) async {
    final state = context.read<StravaActivityReviewState>();
    final analytics = context.read<Analytics>();
    bool confirmed = false;
    final messenger = ScaffoldMessenger.of(context);
    await showAppBottomSheet(
      context: context,
      builder: (context) => StravaMatchesSummaryBottomSheet(
        reviews: state.pendingReviews,
        onSubmit: () => confirmed = true,
      ),
    );

    if (!confirmed) {
      _trackResponse(analytics, AnalyticsResponse.dismiss);
      await reportReviewFailure(messenger, state.rejectReviews(reviews: state.pendingReviews));
    }
  }

  static void _trackResponse(Analytics analytics, String response, [int? selected]) {
    analytics.track(
      AnalyticsEvent.dialogResponse,
      props: {
        AnalyticsProp.dialogName: AnalyticsDialog.stravaReviewActivity,
        AnalyticsProp.sheetType: 'summary',
        AnalyticsProp.response: response,
        AnalyticsProp.selectedMunroCount: ?selected,
      },
    );
  }

  void _review(BuildContext context) {
    onSubmit();
    _trackResponse(context.read<Analytics>(), AnalyticsResponse.review);
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(FoundOnStravaScreen.route);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(
      children: [
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: StravaMatchesSummaryBottomSheetHeader(),
        ),
        const SizedBox(height: 16),
        StravaMatchesSummaryBottomSheetTitle(reviews: reviews),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _review(context),
          child: Row(
            children: [
              Expanded(
                child: StravaMatchesSummaryStatCard(value: '${reviews.length}', label: 'walks to check'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StravaMatchesSummaryStatCard(
                  value: '${reviews.matchCount}',
                  label: 'Munros found',
                  accent: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CtaButton(onPressed: () => _review(context), child: const Text('Review them')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Dismiss', style: TextStyle(color: context.colors.textMuted)),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
