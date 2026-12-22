import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.colors.divider.withAlpha(160),
      highlightColor: context.colors.divider.withAlpha(60),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.colors.divider,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
