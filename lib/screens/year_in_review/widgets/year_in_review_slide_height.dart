import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideHeight extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideHeight({
    super.key,
    required this.yearInReview,
  });

  @override
  Widget build(BuildContext context) {
    final settingsState = context.read<SettingsState>();
    final highest = yearInReview.highestMunroThisYear;
    final time = yearInReview.timeOnTheHill;

    return Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewHeightRidge(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'HEIGHT',
                style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
              ),
              const SizedBox(height: 8),
              Text('Your summits added up to',
                  style: AppTextStyles.yearInReviewHeadline.copyWith(color: context.colors.yearInReviewText)),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 12,
                  children: [
                    Text(
                      settingsState.metricHeight
                          ? yearInReview.totalHeightMeters.thousandsSeparator()
                          : yearInReview.totalHeightFeet.thousandsSeparator(),
                      style: AppTextStyles.yearInReviewIntroYear.copyWith(
                        color: context.colors.yearInReviewAccent,
                      ),
                    ),
                    Text(
                      settingsState.metricHeight ? 'm' : 'ft',
                      style: AppTextStyles.yearInReviewHeadline.copyWith(
                        color: context.colors.yearInReviewAccent,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text('That is ${(yearInReview.totalHeightMeters / 8848).toStringAsFixed(1)}× the height of Mt. Everest',
                  style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted)),
              const SizedBox(height: 28),
              YearInReviewBenNevisCard(count: yearInReview.totalHeightMeters / 1345),
              const SizedBox(height: 12),
              YearInReviewStatRow(
                children: [
                  YearInReviewStatBox(
                    icon: PhosphorIconsBold.arrowLineUp,
                    stat: (settingsState.metricHeight ? highest.meters : highest.feet).thousandsSeparator(),
                    suffix: settingsState.metricHeight ? 'm' : 'ft',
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
        ),
      ],
    );
  }
}
