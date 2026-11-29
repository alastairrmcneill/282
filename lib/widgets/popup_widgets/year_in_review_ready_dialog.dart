import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_primary_button.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_ridge.dart';

class YearInReviewReadyDialog extends StatelessWidget {
  final int year;

  const YearInReviewReadyDialog({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.colors.storyBackgroundEnd,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.colors.storyBackgroundStart, context.colors.storyBackgroundEnd],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: YearInReviewRidge(height: 160)),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: context.colors.storySurface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(PhosphorIconsBold.mountains, size: 30, color: context.colors.storyHighlight),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'YEAR IN REVIEW',
                    style: textTheme.labelMedium?.copyWith(
                      color: context.colors.storyHighlight,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$year',
                      style: textTheme.displayLarge?.copyWith(color: context.colors.storyText),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your year on the hills is ready',
                    style: textTheme.headlineSmall?.copyWith(color: context.colors.storyText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your summits, biggest days and favourite areas from $year, all in one place.',
                    style: textTheme.bodyLarge?.copyWith(color: context.colors.storyTextMuted),
                  ),
                  const SizedBox(height: 28),
                  YearInReviewPrimaryButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: PhosphorIconsBold.play,
                    label: 'See my year',
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        foregroundColor: context.colors.storyTextMuted,
                        minimumSize: const Size(0, 48),
                      ),
                      child: const Text('Maybe later'),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(false),
                icon: Icon(PhosphorIconsBold.x, size: 20, color: context.colors.storyText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
