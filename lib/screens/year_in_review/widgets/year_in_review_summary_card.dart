import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_calculator.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewSummaryCard extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSummaryCard({super.key, required this.yearInReview});

  static const List<Offset> _ridge = [
    Offset(0, 110),
    Offset(70, 70),
    Offset(120, 92),
    Offset(190, 30),
    Offset(250, 85),
    Offset(300, 60),
    Offset(390, 100),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final userName = context.read<UserState>().currentUser?.displayName ?? '';
    final metric = context.read<SettingsState>().metricHeight;
    final height = metric ? yearInReview.totalHeightMeters : yearInReview.totalHeightFeet;
    final count = yearInReview.munrosClimbedThisYear;
    final topArea = YearInReviewCalculator.topAreaThisYear(yearInReview.areas);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.yearInReviewSurface),
        gradient: LinearGradient(
          begin: const Alignment(-0.35, -1),
          end: const Alignment(0.35, 1),
          colors: [colors.yearInReviewGradientStart, colors.yearInReviewDeep, colors.yearInReviewShadow],
          stops: const [0, 0.55, 1],
        ),
        boxShadow: [BoxShadow(color: colors.yearInReviewShadow, blurRadius: 48, offset: const Offset(0, 24))],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: YearInReviewRidge(
              points: _ridge,
              artboardWidth: 390,
              artboardHeight: 150,
              color: colors.yearInReviewAccentFaint,
            ),
          ),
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
                      style: AppTextStyles.yearInReviewEyebrow.copyWith(color: colors.yearInReviewAccent),
                    ),
                    Text('282', style: AppTextStyles.yearInReviewBody.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(userName, style: AppTextStyles.yearInReviewBody.copyWith(color: colors.yearInReviewTextMuted)),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 10,
                  children: [
                    Text('$count', style: AppTextStyles.yearInReviewDisplay),
                    Flexible(
                      child: Text(
                        '${count == 1 ? 'munro' : 'munros'} · ${yearInReview.newMunrosThisYear} new',
                        style: AppTextStyles.yearInReviewSubtitle.copyWith(color: colors.yearInReviewTextMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                YearInReviewMonthBars(monthlyMunros: yearInReview.monthlyMunros, maxBarHeight: 56),
                const SizedBox(height: 18),
                YearInReviewStatRow(
                  children: [
                    YearInReviewStatBox(
                      stat: '${height.thousandsSeparator()}${metric ? 'm' : 'ft'}',
                      label: 'Summit height',
                    ),
                    YearInReviewStatBox(
                      stat: '${yearInReview.uniqueMunrosClimbedTotal}/${YearInReviewCalculator.totalMunros}',
                      label: 'Munros bagged',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                YearInReviewStatRow(
                  children: [
                    YearInReviewStatBox(stat: '${yearInReview.daysInTheHills}', label: 'Days on the hill'),
                    YearInReviewStatBox(stat: topArea?.name ?? '-', label: 'Top area'),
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
