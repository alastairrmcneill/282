import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'achievement_badge_icon.dart';

class AchievementBadgeTile extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const AchievementBadgeTile({
    super.key,
    required this.achievement,
    required this.onTap,
  });

  static const double _verticalPadding = 4;
  static const double _badgeSize = 64;
  static const double _nameGap = 6;
  static const double _nameFontSize = 10;
  static const double _nameLineHeight = 1.2;
  static const int _nameMaxLines = 2;

  /// The height the tile needs for its badge and a two-line name at [textScaler].
  static double heightFor(TextScaler textScaler) =>
      _verticalPadding * 2 +
      _badgeSize +
      _nameGap +
      textScaler.scale(_nameFontSize) * _nameLineHeight * _nameMaxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isCompleted = achievement.completed;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: _verticalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            isCompleted
                ? AchievementBadgeIcon(achievement: achievement, containerSize: _badgeSize)
                : Image.asset('assets/badges/lock.png', width: _badgeSize, height: _badgeSize, fit: BoxFit.contain),
            const SizedBox(height: _nameGap),
            Flexible(
              child: Text(
                achievement.name,
                textAlign: TextAlign.center,
                maxLines: _nameMaxLines,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: _nameFontSize,
                  fontWeight: FontWeight.w500,
                  height: _nameLineHeight,
                  color: isCompleted ? colors.accent : colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
