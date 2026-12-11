import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewSlideHeight extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideHeight({
    super.key,
    required this.yearInReview,
  });

  static const double _everestMeters = 8848;
  static const double _benNevisMeters = 1345;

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
    final metric = context.read<SettingsState>().metricHeight;
    final unit = metric ? 'm' : 'ft';
    final totalHeight = metric ? yearInReview.totalHeightMeters : yearInReview.totalHeightFeet;
    final highest = yearInReview.highestMunroThisYear;
    final time = yearInReview.timeOnTheHill;

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewRidge(
            points: _ridge,
            artboardWidth: 390,
            artboardHeight: 150,
            color: context.colors.yearInReviewAccentFaint,
          ),
        ),
        YearInReviewSlideBody(
          children: [
            const YearInReviewSlideHeader(eyebrow: 'Height', title: 'Your summits added up to'),
            const SizedBox(height: 16),
            YearInReviewHeroNumber.count(
              count: totalHeight,
              format: (value) => value.thousandsSeparator(),
              unit: unit,
            ),
            const SizedBox(height: 12),
            Text(
              'That is ${(yearInReview.totalHeightMeters / _everestMeters).toStringAsFixed(1)}× the height of Mt. Everest',
              style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
            ),
            const SizedBox(height: 28),
            YearInReviewBenNevisCard(count: yearInReview.totalHeightMeters / _benNevisMeters),
            const SizedBox(height: 12),
            YearInReviewStatRow(
              children: [
                YearInReviewStatBox(
                  icon: PhosphorIconsBold.arrowLineUp,
                  stat: (metric ? highest.meters : highest.feet).thousandsSeparator(),
                  suffix: unit,
                  label: 'Highest: ${highest.name}',
                ),
                YearInReviewStatBox(
                  icon: PhosphorIconsBold.timer,
                  stat: '${time.inHours}h ${time.inMinutes.remainder(60)}m',
                  label: 'Time logged on the hill',
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
