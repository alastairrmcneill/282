import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class FadeRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;

  FadeRoute({required this.builder, super.settings});

  // navigator is set before the route's animation controller is created
  AppMotion get _motion => navigator!.context.motion;

  @override
  Duration get transitionDuration => _motion.slow;

  @override
  Duration get reverseTransitionDuration => _motion.base;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: context.motion.standard),
      child: child,
    );
  }
}
