import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_formatters.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_pill.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_progress_segments.dart';

class YearInReviewAreaRow extends StatelessWidget {
  final int rank;
  final YearInReviewArea area;

  const YearInReviewAreaRow({
    super.key,
    required this.rank,
    required this.area,
  });

  String get _detail {
    if (area.newMunros > 0) return '+${area.newMunros} new';
    return '${area.repeatMunros} ${YearInReviewFormatters.plural(area.repeatMunros, 'repeat climb')}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '$rank',
                  style: textTheme.bodyMedium?.copyWith(color: context.colors.storyTextMuted, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      area.area,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: context.colors.storyText,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      _detail,
                      style: textTheme.bodySmall?.copyWith(
                        color: area.newMunros > 0 ? context.colors.storyHighlight : context.colors.storyTextMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (area.completedThisYear) ...[
                const YearInReviewPill(label: 'Complete', icon: PhosphorIconsBold.check, filled: true),
                const SizedBox(width: 10),
              ],
              Text.rich(
                TextSpan(
                  text: '${area.baggedByYearEnd}',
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
            child: YearInReviewProgressSegments(
              before: area.baggedBefore,
              added: area.newMunros,
              total: area.areaTotal,
              height: 6,
            ),
          ),
        ],
      ),
    );
  }
}
