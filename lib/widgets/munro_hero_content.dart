import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/widgets/app_cached_image.dart';
import 'package:two_eight_two/widgets/overlay_gradient.dart';

class MunroHeroContent extends StatelessWidget {
  final String imageUrl;
  final Widget? title;
  final double titleBottom;

  const MunroHeroContent({super.key, required this.imageUrl, this.title, this.titleBottom = 0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AppCachedImage(imageUrl: imageUrl),
        if (title != null) ...[
          const OverlayGradient(),
          Positioned(left: 16, bottom: titleBottom, child: title!),
        ],
      ],
    );
  }
}
