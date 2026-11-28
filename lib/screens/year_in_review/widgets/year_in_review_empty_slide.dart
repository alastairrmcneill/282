import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_primary_button.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_ridge.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_scroll_view.dart';

class YearInReviewEmptySlide extends StatelessWidget {
  final int year;

  const YearInReviewEmptySlide({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(left: 0, right: 0, bottom: 0, child: YearInReviewRidge()),
        YearInReviewSlideScrollView(
          padding: const EdgeInsets.fromLTRB(36, 24, 36, 80),
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.colors.storySurface,
                border: Border.all(color: context.colors.storyHighlightMuted, width: 2),
              ),
              child: Icon(PhosphorIconsBold.mountains, size: 56, color: context.colors.storyHighlight),
            ),
            const SizedBox(height: 32),
            Text(
              'No summits logged in $year',
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText),
            ),
            const SizedBox(height: 12),
            Text(
              'Climbed a munro this year? Log it and your Year in Review will fill itself in.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted),
            ),
            const SizedBox(height: 32),
            YearInReviewPrimaryButton(
              icon: PhosphorIconsBold.plus,
              label: 'Log past munros',
              onPressed: () {
                context.read<BulkMunroUpdateState>().setStartingBulkMunroUpdateList =
                    context.read<MunroCompletionState>().munroCompletions;
                context.read<MunroState>().clearFilterAndSorting();
                Navigator.of(context).pushReplacementNamed(BulkMunroUpdateScreen.route);
              },
            ),
          ],
        ),
      ],
    );
  }
}
