import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSummaryCard extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSummaryCard({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final user = context.read<UserState>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final metric = context.read<SettingsState>().metricHeight;
    final height = metric ? yearInReview.totalHeightMeters : yearInReview.totalHeightFeet;
    final areas = yearInReview.areas;
    final topArea =
        areas.isEmpty ? '-' : areas.reduce((a, b) => b.munrosClimbedThisYear > a.munrosClimbedThisYear ? b : a).name;
    final count = yearInReview.munrosClimbedThisYear;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.colors.yearInReviewCardBorder),
        gradient: LinearGradient(
          begin: const Alignment(-0.35, -1),
          end: const Alignment(0.35, 1),
          colors: [
            context.colors.yearInReviewCardGradientStart,
            context.colors.yearInReviewCardGradientMiddle,
            context.colors.yearInReviewCardGradientEnd,
          ],
          stops: const [0, 0.55, 1],
        ),
        boxShadow: [
          BoxShadow(
            color: context.colors.yearInReviewShadow.withValues(alpha: 0.5),
            blurRadius: 48,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(left: 0, right: 0, bottom: 0, child: YearInReviewHeightRidge()),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MY ${yearInReview.year} ON THE HILLS',
                      style: AppTextStyles.yearInReviewEyebrow.copyWith(
                        letterSpacing: 1.4,
                        color: context.colors.yearInReviewAccent,
                      ),
                    ),
                    Text(
                      '282',
                      style: AppTextStyles.yearInReviewRank.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: context.colors.yearInReviewText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.displayName ?? '',
                  style: AppTextStyles.yearInReviewRank.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.colors.yearInReviewTextMuted,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 10,
                  children: [
                    Text(
                      '$count',
                      style: AppTextStyles.yearInReviewYear.copyWith(
                        color: context.colors.yearInReviewText,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        '${count == 1 ? 'munro' : 'munros'} · ${yearInReview.newMunrosThisYear} new',
                        style: AppTextStyles.yearInReviewSubtitle.copyWith(
                          color: context.colors.yearInReviewTextMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                YearInReviewSummaryBars(monthlyMunros: yearInReview.monthlyMunros),
                const SizedBox(height: 18),
                YearInReviewStatRow(
                  children: [
                    YearInReviewSummaryStat(
                      value: '${height.thousandsSeparator()}${metric ? 'm' : 'ft'}',
                      label: 'Summit height',
                    ),
                    YearInReviewSummaryStat(
                      value: '${yearInReview.uniqueMunrosClimbedTotal}/282',
                      label: 'Munros bagged',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                YearInReviewStatRow(
                  children: [
                    YearInReviewSummaryStat(value: '${yearInReview.daysInTheHills}', label: 'Days on the hill'),
                    YearInReviewSummaryStat(value: topArea, label: 'Top area'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
