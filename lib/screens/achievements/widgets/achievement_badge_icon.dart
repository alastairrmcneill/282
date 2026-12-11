import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'achievement_type_icon.dart';

class AchievementBadgeIcon extends StatelessWidget {
  final Achievement achievement;
  final double containerSize;
  final double iconSize;

  const AchievementBadgeIcon({
    super.key,
    required this.achievement,
    this.containerSize = 60,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isCompleted = achievement.completed;

    return Image.asset(
      'assets/badges/${isCompleted ? achievement.achievementId : 'lock'}.png',
      width: containerSize,
      height: containerSize,
      fit: BoxFit.fitHeight,
      alignment: Alignment.center,
      // Falls back to the generic type icon if achievementId has no matching PNG in assets/badges/.
      errorBuilder: (context, error, stackTrace) => Icon(
        achievementTypeIcon(achievement.type),
        size: iconSize,
        color: isCompleted ? colors.accent : colors.middleGrey,
      ),
    );
  }
}
