import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class StravaFeatureTile extends StatelessWidget {
  final IconData icon;
  final Widget child;

  const StravaFeatureTile({super.key, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.accent.withValues(alpha: 0.08),
            ),
            child: Icon(icon, size: 24, color: context.colors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}
