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
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            children: [
              Container(width: constraints.maxWidth * beforeFraction, color: context.colors.yearInReviewAccentMuted),
              Container(width: constraints.maxWidth * addedFraction, color: context.colors.yearInReviewAccent),
            ],
          ),
        ),
      ),
    );
  }
}
