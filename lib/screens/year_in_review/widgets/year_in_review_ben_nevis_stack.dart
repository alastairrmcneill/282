import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_surface_card.dart';

class YearInReviewBenNevisStack extends StatelessWidget {
  final int count;

  const YearInReviewBenNevisStack({super.key, required this.count});

  static const int perRow = 13;
  static const int maxPeaks = perRow * 3;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final shown = count.clamp(0, maxPeaks);

    return YearInReviewSurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              Icon(PhosphorIconsBold.stack, size: 20, color: context.colors.storyHighlight),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ben Nevis, stacked',
                  style: textTheme.bodyMedium?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '$count×',
                style: textTheme.headlineSmall?.copyWith(color: context.colors.storyText, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          if (shown > 0) ...[
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.maxWidth / perRow;
                return Wrap(
                  children: List.generate(
                    shown,
                    (_) => SizedBox(
                      width: size,
                      height: size * 0.8,
                      child: Icon(PhosphorIconsFill.mountains, size: size * 0.9, color: context.colors.storyHighlight),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
