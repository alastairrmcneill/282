import 'package:material_ui/material_ui.dart';

class OnboardingPageColumn extends StatelessWidget {
  const OnboardingPageColumn({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Bottom-aligned like a plain Column, but scrolls on screens too short to fit it all.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: children,
          ),
        ),
      ),
    );
  }
}
