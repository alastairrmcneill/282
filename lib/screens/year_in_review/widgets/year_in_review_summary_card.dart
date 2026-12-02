import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_month_bar_chart.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_ridge.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_grid.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_stat_tile.dart';

class YearInReviewSummaryCard extends StatelessWidget {
  final YearInReview review;
  final String? displayName;

  const YearInReviewSummaryCard({
    super.key,
    required this.review,
    this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final metric = context.watch<SettingsState>().metricHeight;
    final topArea = review.areas.isEmpty ? null : review.areas.first.area;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: context.colors.storySurface),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.colors.storyCardStart, context.colors.storyCardEnd],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: YearInReviewRidge(height: 140)),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'MY ${review.year} ON THE HILLS',
                          style: textTheme.labelMedium?.copyWith(
                            color: context.colors.storyHighlight,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      Text(
                        '282',
                        style: textTheme.titleMedium?.copyWith(
                          color: context.colors.storyText,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  if (displayName != null && displayName!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(displayName!, style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted)),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${review.totalSummits}',
                        style: textTheme.displayLarge?.copyWith(color: context.colors.storyText, fontSize: 88),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          '${YearInReviewFormatters.plural(review.totalSummits, 'munro')} · ${review.newMunros} new',
                          style: textTheme.titleMedium?.copyWith(
                            color: context.colors.storyText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  YearInReviewMonthBarChart(
                    monthlyCounts: review.monthlyCounts,
                    highlightedMonth: review.busiestMonth,
                    height: 76,
                    showCounts: false,
                  ),
                  const SizedBox(height: 18),
                  YearInReviewStatGrid(
                    tiles: [
                      YearInReviewStatTile(
                        value: YearInReviewFormatters.height(
                          meters: review.totalMeters,
                          feet: review.totalFeet,
                          metric: metric,
                        ),
                        label: 'Summit height',
                      ),
                      YearInReviewStatTile(value: '${review.totalBaggedAtYearEnd}/282', label: 'Munros bagged'),
                      YearInReviewStatTile(value: '${review.daysOnHill}', label: 'Days on the hill'),
                      if (topArea != null) YearInReviewStatTile(value: topArea, label: 'Top area'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('282app.uk', style: textTheme.labelMedium?.copyWith(color: context.colors.storyTextMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
