import 'package:material_ui/material_ui.dart';

/// Applies a fixed font scale, as if the user had picked a larger text size in
/// their device's accessibility settings.
class MaestroTextScale extends StatelessWidget {
  const MaestroTextScale({super.key, required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: child,
    );
  }
}
