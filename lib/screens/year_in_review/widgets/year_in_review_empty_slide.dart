import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_slide_scroll_view.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewEmptySlide extends StatelessWidget {
  final int year;

  const YearInReviewEmptySlide({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return YearInReviewSlideScrollView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(PhosphorIconsBold.mountains, size: 48, color: context.colors.storyHighlight),
        const SizedBox(height: 24),
        Text('No summits logged in $year', style: textTheme.headlineMedium?.copyWith(color: context.colors.storyText)),
        const SizedBox(height: 12),
        Text(
          'Climbed a munro this year? Log it and your Year in Review will fill itself in.',
          style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted),
        ),
        const SizedBox(height: 32),
        PrimaryButton(
          onPressed: () {
            context.read<BulkMunroUpdateState>().setStartingBulkMunroUpdateList =
                context.read<MunroCompletionState>().munroCompletions;
            context.read<MunroState>().clearFilterAndSorting();
            Navigator.of(context).pushReplacementNamed(BulkMunroUpdateScreen.route);
          },
          child: const Text('Log past munros'),
        ),
      ],
    );
  }
}
