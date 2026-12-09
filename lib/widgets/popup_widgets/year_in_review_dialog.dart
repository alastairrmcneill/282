import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewDialog extends StatelessWidget {
  final int year;

  const YearInReviewDialog({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final mutedText = colors.yearInReviewText.withValues(alpha: 0.7);

    return Dialog(
      backgroundColor: colors.yearInReviewGradientEnd,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      clipBehavior: Clip.antiAlias,
      elevation: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.yearInReviewGradientStart, colors.yearInReviewGradientEnd],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 160,
              child: YearInReviewDialogRidge(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'YEAR IN REVIEW',
                    style: AppTextStyles.yearInReviewEyebrow.copyWith(color: colors.yearInReviewHighlight),
                  ),
                  Text(
                    '$year',
                    style: AppTextStyles.yearInReviewYear.copyWith(color: colors.yearInReviewText),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your year on the hills is ready',
                    style: textTheme.headlineSmall?.copyWith(color: colors.yearInReviewText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your summits, biggest days and favourite areas from $year, all in one place.',
                    style: textTheme.bodyLarge?.copyWith(color: mutedText),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    height: 56,
                    backgroundColor: colors.yearInReviewAccent,
                    foregroundColor: colors.yearInReviewShadow,
                    child: Text(
                      'See my year',
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        foregroundColor: mutedText,
                        textStyle: textTheme.labelLarge,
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
                onPressed: () => Navigator.of(context).pop(false),
                tooltip: 'Close',
                iconSize: 20,
                color: colors.yearInReviewText,
                icon: const Icon(PhosphorIconsBold.x),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
