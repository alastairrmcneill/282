import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewStatBox extends StatelessWidget {
  final String stat;
  final String label;
  final String? suffix;
  final IconData? icon;
  const YearInReviewStatBox({
    super.key,
    required this.stat,
    required this.label,
    this.suffix,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = context.colors.yearInReviewTextMuted;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: context.colors.yearInReviewSurface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (icon != null) Icon(icon, size: 22, color: context.colors.yearInReviewAccent),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: stat,
                children: [
                  if (suffix != null)
                    TextSpan(text: suffix, style: AppTextStyles.yearInReviewTitle.copyWith(color: mutedColor)),
                ],
              ),
              maxLines: 1,
              style: AppTextStyles.yearInReviewStat,
            ),
          ),
          Text(label, style: AppTextStyles.yearInReviewBodySmall.copyWith(color: mutedColor)),
        ],
      ),
    );
  }
}
