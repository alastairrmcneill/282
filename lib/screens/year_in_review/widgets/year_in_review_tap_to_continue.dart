import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewTapToContinue extends StatelessWidget {
  final VoidCallback onContinue;

  const YearInReviewTapToContinue({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.yearInReviewTextMuted;
    return GestureDetector(
      onTap: onContinue,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Tap to continue',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
          ),
          Icon(PhosphorIconsBold.caretRight, size: 16, color: color),
        ],
      ),
    );
  }
}
