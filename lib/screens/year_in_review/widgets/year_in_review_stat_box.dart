import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewStatBox extends StatelessWidget {
  final IconData? icon;
  final String stat;
  final String suffix;
  final String label;
  const YearInReviewStatBox({
    super.key,
    this.icon,
    required this.stat,
    this.suffix = "",
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: context.colors.yearInReviewSurface,
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (icon != null) Icon(icon, size: 22, color: context.colors.yearInReviewAccent),
            Row(
              textBaseline: TextBaseline.alphabetic,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              children: [
                Text(
                  stat,
                  style: AppTextStyles.yearInReviewStat.copyWith(color: context.colors.yearInReviewText),
                ),
                Text(
                  suffix,
                  style: AppTextStyles.yearInReviewStatSuffix.copyWith(color: context.colors.yearInReviewTextMuted),
                ),
              ],
            ),
            Text(
              label,
              style: AppTextStyles.yearInReviewStatSuffix
                  .copyWith(color: context.colors.yearInReviewTextMuted, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
