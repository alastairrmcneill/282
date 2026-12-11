import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class ProfileYearInReviewCard extends StatelessWidget {
  const ProfileYearInReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remoteConfig = context.read<RemoteConfigState>();
    final year = remoteConfig.config.yearInReviewYear;

    return InkWell(
      onTap: () {
        context.read<AppHaptics>().selection();

        Navigator.of(context).pushNamed(
          YearInReviewScreen.route,
          arguments: YearInReviewScreenArgs(year: year, source: AnalyticsSource.profileCard),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.yearInReviewAccentMuted, width: 1.5),
          gradient: LinearGradient(
            colors: [
              colors.yearInReviewGradientStart,
              colors.yearInReviewGradientEnd,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: colors.yearInReviewText),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'YEAR IN REVIEW',
                      style: AppTextStyles.yearInReviewEyebrow.copyWith(color: colors.yearInReviewAccent),
                    ),
                    const SizedBox(height: 4),
                    Text('$year', style: AppTextStyles.yearInReviewDisplay.copyWith(fontSize: 72)),
                    const SizedBox(height: 12),
                    Text(
                      'Your year in the hills is ready',
                      style: AppTextStyles.yearInReviewSubtitle.copyWith(color: colors.yearInReviewTextMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
