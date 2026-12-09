import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewCommunityStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const YearInReviewCommunityStatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 14,
        children: [
          Icon(icon, size: 24, color: colors.yearInReviewAccent),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextStyles.yearInReviewSubtitle.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: colors.yearInReviewText,
                  ),
                ),
                Text(
                  label,
                  style: AppTextStyles.yearInReviewRank.copyWith(
                    fontWeight: FontWeight.w400,
                    color: colors.yearInReviewTextMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
