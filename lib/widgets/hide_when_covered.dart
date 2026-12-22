import 'package:material_ui/material_ui.dart';

/// Hides native platform views (e.g. maps) while another route is pushed over this one.
class HideWhenCovered extends StatelessWidget {
  final Widget child;

  const HideWhenCovered({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final secondaryAnimation = ModalRoute.of(context)?.secondaryAnimation;
    if (secondaryAnimation == null) return child;

    return AnimatedBuilder(
      animation: secondaryAnimation,
      child: child,
      builder: (context, child) => Offstage(offstage: secondaryAnimation.value > 0, child: child),
    );
  }
}
