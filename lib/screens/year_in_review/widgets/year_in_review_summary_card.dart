import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_month_bar_chart.dart';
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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.colors.storyBackgroundStart, context.colors.storyBackgroundEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(PhosphorIconsBold.mountains, color: context.colors.storyHighlight, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'My ${review.year} on the hills',
                  style: textTheme.titleMedium?.copyWith(color: context.colors.storyText),
                ),
              ),
            ],
          ),
          if (displayName != null && displayName!.isNotEmpty)
            Text(displayName!, style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted)),
          const SizedBox(height: 16),
          Text(
            '${review.totalSummits}',
            style: textTheme.displaySmall?.copyWith(color: context.colors.storyText, height: 1),
          ),
          Text(
            '${YearInReviewFormatters.plural(review.totalSummits, 'summit')} · ${review.newMunros} new',
            style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted),
          ),
          const SizedBox(height: 16),
          YearInReviewStatGrid(
            tiles: [
              YearInReviewStatTile(
                icon: PhosphorIconsBold.arrowLineUp,
                value:
                    YearInReviewFormatters.height(meters: review.totalMeters, feet: review.totalFeet, metric: metric),
                label: 'Summit height',
              ),
              YearInReviewStatTile(
                icon: PhosphorIconsBold.flag,
                value: '${review.totalBaggedAtYearEnd}/282',
                label: 'Munros bagged',
              ),
              if (review.busiestMonth != null)
                YearInReviewStatTile(
                  icon: PhosphorIconsBold.calendarStar,
                  value: YearInReviewFormatters.monthName(review.busiestMonth!),
                  label: 'Busiest month',
                ),
              if (topArea != null)
                YearInReviewStatTile(icon: PhosphorIconsBold.mapPin, value: topArea, label: 'Top area'),
            ],
          ),
          const SizedBox(height: 16),
          YearInReviewMonthBarChart(
            monthlyCounts: review.monthlyCounts,
            highlightedMonth: review.busiestMonth,
            height: 90,
          ),
          const SizedBox(height: 12),
          Text('282app.uk', style: textTheme.labelMedium?.copyWith(color: context.colors.storyTextMuted)),
        ],
      ),
    );
  }
}
