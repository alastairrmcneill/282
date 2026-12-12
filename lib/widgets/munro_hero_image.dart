import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/widgets/app_cached_image.dart';
import 'package:two_eight_two/widgets/munro_hero_content.dart';
import 'package:two_eight_two/widgets/overlay_gradient.dart';

class MunroHeroImage extends StatelessWidget {
  final String tag;
  final MunroHeroContent content;
  final BorderRadius listRadius;

  const MunroHeroImage({
    super.key,
    required this.tag,
    required this.content,
    this.listRadius = const BorderRadius.all(Radius.circular(15)),
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (context, animation, direction, fromContext, toContext) {
        final from = (fromContext.widget as Hero).child as MunroHeroContent;
        final to = (toContext.widget as Hero).child as MunroHeroContent;
        final isPush = direction == HeroFlightDirection.push;
        final list = isPush ? from : to;
        final detail = isPush ? to : from;

        // The route animation runs 0 (list) to 1 (detail), and back again on pop
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value.clamp(0.0, 1.0);
            final bottom =
                list.title == null ? detail.titleBottom : lerpDouble(list.titleBottom, detail.titleBottom, t)!;
            return ClipRRect(
              borderRadius: BorderRadius.lerp(listRadius, BorderRadius.zero, t)!,
              child: Material(
                type: MaterialType.transparency,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppCachedImage(imageUrl: detail.imageUrl),
                    Opacity(
                      opacity: list.title == null ? t : 1,
                      child: const Stack(children: [OverlayGradient()]),
                    ),
                    if (list.title != null)
                      Positioned(left: 16, bottom: bottom, child: Opacity(opacity: 1 - t, child: list.title)),
                    Positioned(left: 16, bottom: bottom, child: Opacity(opacity: t, child: detail.title)),
                  ],
                ),
              ),
            );
          },
        );
      },
      child: content,
    );
  }
}
