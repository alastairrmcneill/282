import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  const YearInReviewSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: context.colors.storySurface,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
