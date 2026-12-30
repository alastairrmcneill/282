import 'package:two_eight_two/analytics/analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/nav/helpers/report_review_failure.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/screens/found_on_strava/widgets/widgets.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class FoundOnStravaScreen extends StatelessWidget {
  static const String route = '/found_on_strava';
  const FoundOnStravaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stravaActivityReviewState = context.watch<StravaActivityReviewState>();
    final hasPendingReviews = stravaActivityReviewState.pendingReviews.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text("Found on Strava"),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: AnimatedSwitcher(
          duration: context.motion.slow,
          child: hasPendingReviews
              ? Column(
                  children: [
                    const SizedBox(height: 16),
                    FoundOnStravaSubtitle(reviews: stravaActivityReviewState.pendingReviews),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(top: 16, bottom: 16),
                        children: [
                          for (final (index, review) in stravaActivityReviewState.pendingReviews.indexed)
                            StaggeredEntrance(
                              key: ValueKey(review.activity.id),
                              index: index,
                              child: ActivityCard(review: review),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      child: Text(
                        'None of these were munro days',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          decorationStyle: TextDecorationStyle.solid,
                          color: context.colors.textMuted,
                        ),
                      ),
                      onPressed: () {
                        context.read<Analytics>().track(
                          AnalyticsEvent.stravaReviewRejectedAll,
                          props: {AnalyticsProp.walkCount: stravaActivityReviewState.pendingReviews.length},
                        );
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.of(context).pop();
                        reportReviewFailure(
                          messenger,
                          stravaActivityReviewState.rejectReviews(
                            reviews: stravaActivityReviewState.pendingReviews,
                          ),
                        );
                      },
                    ),
                    const PoweredByStravaLogo(),
                    const SizedBox(height: 20),
                  ],
                )
              : const Align(alignment: Alignment.topCenter, child: FoundOnStravaEmptyState()),
        ),
      ),
    );
  }
}
