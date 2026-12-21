import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/theme.dart';

class ChallengeProgressCard extends StatelessWidget {
  final int completedCount;
  final int goal;

  const ChallengeProgressCard({
    super.key,
    required this.completedCount,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (completedCount / goal).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.border, width: 0.65),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.colors.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(PhosphorIconsRegular.trophy, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateTime.now().year} Progress',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '$completedCount munros completed so far',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: progress),
            duration: context.motion.celebrate,
            builder: (context, value, child) => LinearProgressIndicator(
              value: value,
              backgroundColor: context.colors.border,
              valueColor: AlwaysStoppedAnimation(context.colors.accent),
              borderRadius: BorderRadius.circular(4),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
