import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

/// Shows progress made before this year (muted) followed by progress added this year (bright).
/// [before] and [added] are fractions of the whole bar, 0 to 1.
class YearInReviewProgressBar extends StatelessWidget {
  final double before;
  final double added;
  final double height;
  const YearInReviewProgressBar({
    super.key,
    required this.before,
    required this.added,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final beforeFraction = before.clamp(0.0, 1.0);
    final addedFraction = added.clamp(0.0, 1.0 - beforeFraction);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: context.colors.yearInReviewSurface,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1000),
          builder: (context, progress, _) => LayoutBuilder(
            builder: (context, constraints) {
              // Fill past progress first, then this year's on top, each with its own ease
              final beforeProgress = Curves.easeOutQuad.transform((progress * 2).clamp(0.0, 1.0));
              final addedProgress = Curves.easeOutQuad.transform((progress * 2 - 1).clamp(0.0, 1.0));
              return Row(
                children: [
                  Container(
                    width: constraints.maxWidth * beforeFraction * beforeProgress,
                    color: context.colors.yearInReviewAccentMuted,
                  ),
                  Container(
                    width: constraints.maxWidth * addedFraction * addedProgress,
                    color: context.colors.yearInReviewAccent,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
