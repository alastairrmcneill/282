import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class YearInReviewReadyDialog extends StatelessWidget {
  final int year;

  const YearInReviewReadyDialog({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [context.colors.storyBackgroundStart, context.colors.storyBackgroundEnd],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(PhosphorIconsBold.mountains, size: 48, color: context.colors.storyHighlight),
            const SizedBox(height: 16),
            Text(
              'Your $year Year in Review is ready',
              style: textTheme.headlineSmall?.copyWith(color: context.colors.storyText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your summits, biggest days and favourite areas from $year, all in one place.',
              style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('See my year'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Maybe later', style: textTheme.labelLarge?.copyWith(color: context.colors.storyTextMuted)),
            ),
          ],
        ),
      ),
    );
  }
}
