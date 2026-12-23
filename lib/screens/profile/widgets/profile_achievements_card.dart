import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/achievements/widgets/achievement_badge_icon.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';

class ProfileAchievementsCard extends StatelessWidget {
  const ProfileAchievementsCard({super.key});

  List<Achievement> _selectPreview(List<Achievement> achievements) {
    final completed = achievements.where((a) => a.completed).toList();
    if (completed.length >= 8) return completed.take(8).toList();

    final incomplete = achievements.where((a) => !a.completed).toList()..shuffle();
    return [...completed, ...incomplete.take(8 - completed.length)];
  }

  @override
  Widget build(BuildContext context) {
    final achievementsState = context.watch<AchievementsState>();
    final achievements = achievementsState.achievements.where((a) => a.type != AchievementTypes.annualGoal).toList();
    final completedCount = achievements.where((a) => a.completed).length;
    final preview = _selectPreview(achievements);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.read<AppHaptics>().selection();
          Navigator.of(context).pushNamed(AchievementListScreen.route);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AchievementsHeader(
                completedCount: completedCount,
                total: achievements.length,
              ),
              const SizedBox(height: 12),
              _AchievementsGrid(achievements: preview),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementsHeader extends StatelessWidget {
  final int completedCount;
  final int total;

  const _AchievementsHeader({required this.completedCount, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: context.colors.starColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(PhosphorIconsRegular.trophy, color: context.colors.starColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Achievements',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w500, color: context.colors.textPrimary),
              ),
              Text(
                '$completedCount / $total earned',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: context.colors.textMuted, size: 20),
      ],
    );
  }
}

class _AchievementsGrid extends StatelessWidget {
  final List<Achievement> achievements;

  const _AchievementsGrid({required this.achievements});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // Otherwise it attaches to the tab's PrimaryScrollController, which drives the outer profile scroll view
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) => _AchievementTile(achievement: achievements[index]),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final Achievement achievement;

  const _AchievementTile({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        context.read<AppHaptics>().selection();
        context.read<Analytics>().track(
          AnalyticsEvent.achievementTapped,
          props: {
            AnalyticsProp.achievementId: achievement.achievementId,
            AnalyticsProp.achievementName: achievement.name,
            AnalyticsProp.status: achievement.completed ? 'unlocked' : 'locked',
          },
        );
        Navigator.of(context).pushNamed(
          AchievementDetailScreen.route,
          arguments: AchievementDetailsScreenArgs(achievement: achievement),
        );
      },
      child: achievement.completed
          ? AchievementBadgeIcon(
              achievement: achievement,
              containerSize: 48,
              iconSize: 20,
            )
          : Image.asset('assets/badges/lock.png', width: 48, height: 48, fit: BoxFit.contain),
    );
  }
}
