import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_pill.dart';

class YearInReviewAreaRow extends StatelessWidget {
  final int rank;
  final YearInReviewArea area;

  const YearInReviewAreaRow({
    super.key,
    required this.rank,
    required this.area,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fraction = area.areaTotal == 0 ? 0.0 : area.munroCount / area.areaTotal;
    final complete = area.areaTotal > 0 && area.munroCount >= area.areaTotal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '$rank',
                  style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: Text(
                  area.area,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w600),
                ),
              ),
              if (complete) ...[
                const YearInReviewPill(label: 'Complete', icon: PhosphorIconsBold.check, filled: true),
                const SizedBox(width: 10),
              ],
              Text.rich(
                TextSpan(
                  text: '${area.munroCount}',
                  children: [
                    TextSpan(
                      text: '/${area.areaTotal}',
                      style: TextStyle(color: context.colors.storyTextMuted, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
                style: textTheme.bodyMedium?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: fraction),
                duration: Duration(milliseconds: 600 + rank * 80),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: context.colors.storySurface,
                  valueColor: AlwaysStoppedAnimation(context.colors.storyHighlight),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
