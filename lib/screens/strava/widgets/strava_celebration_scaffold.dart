import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/strava/strava_connected_colors.dart';

/// Fixed dark green backdrop with a glow behind the top of the content.
class StravaCelebrationScaffold extends StatelessWidget {
  final List<Widget> children;

  final Alignment glowCenter;
  final double glowRadius;
  final double glowOpacity;
  final double glowStop;

  const StravaCelebrationScaffold({
    super.key,
    required this.children,
    this.glowCenter = const Alignment(0, -0.6),
    this.glowRadius = 1.1,
    this.glowOpacity = 0.32,
    this.glowStop = 0.64,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StravaConnectedColors.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: glowCenter,
            radius: glowRadius,
            colors: [context.colors.accent.withValues(alpha: glowOpacity), StravaConnectedColors.background],
            stops: [0, glowStop],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: children),
          ),
        ),
      ),
    );
  }
}
