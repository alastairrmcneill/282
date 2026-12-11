import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewEmpty extends StatelessWidget {
  final int year;
  final VoidCallback onClose;
  final VoidCallback onLogPastMunros;
  const YearInReviewEmpty({
    super.key,
    required this.year,
    required this.onClose,
    required this.onLogPastMunros,
  });

  static const List<Offset> _ridge = [
    Offset(0, 100),
    Offset(60, 55),
    Offset(100, 80),
    Offset(165, 20),
    Offset(215, 70),
    Offset(260, 42),
    Offset(320, 88),
    Offset(390, 60),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: YearInReviewRidge(
            points: _ridge,
            artboardWidth: 390,
            artboardHeight: 160,
            color: colors.yearInReviewAccentFaint,
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'No summits logged in $year',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.yearInReviewHeadlineLarge.copyWith(color: colors.yearInReviewText),
                ),
                const SizedBox(height: 12),
                Text(
                  'Climbed a munro this year? Log it and your Year in Review will fill itself in.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.yearInReviewBody.copyWith(color: colors.yearInReviewTextMuted),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  width: null,
                  height: 56,
                  backgroundColor: colors.yearInReviewAccent,
                  foregroundColor: colors.yearInReviewDeep,
                  onPressed: onLogPastMunros,
                  analyticsEvent: AnalyticsEvent.yearInReviewLogMunrosTapped,
                  analyticsProperties: {AnalyticsProp.year: year},
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      Icon(PhosphorIconsBold.plus, size: 20),
                      Text('Log past munros'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 12,
          child: SafeArea(
            child: IconButton(
              onPressed: () {
                context.read<AppHaptics>().success();
                onClose();
              },
              tooltip: 'Close',
              color: colors.yearInReviewText,
              icon: const Icon(PhosphorIconsBold.x),
            ),
          ),
        ),
      ],
    );
  }
}
