import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/config/app_config.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_availability.dart';

class ProfileYearInReviewCard extends StatelessWidget {
  const ProfileYearInReviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDev = context.read<FlavorState>().environment == AppEnvironment.dev;
    final config = context.watch<RemoteConfigState>().config;
    final year = YearInReviewAvailability.reviewYear(DateTime.now(), config: config, alwaysAvailable: isDev);
    if (year == null) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [context.colors.storyBackgroundStart, context.colors.storyBackgroundEnd],
            ),
          ),
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(
              YearInReviewScreen.route,
              arguments: YearInReviewScreenArgs(year: year),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: context.colors.storySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(PhosphorIconsBold.sparkle, color: context.colors.storyHighlight, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your $year Year in Review',
                          style: textTheme.titleMedium?.copyWith(color: context.colors.storyText),
                        ),
                        Text(
                          'See your year on the hills',
                          style: textTheme.bodySmall?.copyWith(color: context.colors.storyTextMuted),
                        ),
                      ],
                    ),
                  ),
                  Icon(PhosphorIconsRegular.caretRight, color: context.colors.storyText, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
