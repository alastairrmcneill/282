import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewPrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;

  const YearInReviewPrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
  });

  // Highlight fill keeps contrast on the dark story background, unlike the app accent.
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.storyHighlight,
          foregroundColor: context.colors.storyOnHighlight,
          disabledBackgroundColor: context.colors.storyHighlightMuted,
          disabledForegroundColor: context.colors.storyOnHighlight,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 10),
            ],
            Text(label),
          ],
        ),
      ),
    );
  }
}
