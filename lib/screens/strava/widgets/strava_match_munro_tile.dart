import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/strava/helpers/match_strava_activity.dart';
import 'package:two_eight_two/screens/strava/widgets/repeat_badge.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaMatchMunroTile extends StatelessWidget {
  final StravaMunroMatch munroMatch;
  final bool isSelected;
  final bool isRepeat;
  final VoidCallback onToggle;

  const StravaMatchMunroTile({
    super.key,
    required this.munroMatch,
    required this.isSelected,
    required this.isRepeat,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final activity = munroMatch.stravaActivity;
    final distanceM = activity.distanceM;
    final date = DateFormat('d MMM yyyy').format(activity.startDate.toLocal());
    final details = [
      date,
      if (!isRepeat) activity.activityType,
      if (!isRepeat && distanceM != null) '${(distanceM / 1000).toStringAsFixed(1)} km',
    ].join('  •  ');

    return SelectableMunroCard(
      name: munroMatch.munro.name,
      subtitle: Row(
        children: [
          Text(details, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted)),
          if (isRepeat) const RepeatBadge(),
        ],
      ),
      selected: isSelected,
      onToggle: onToggle,
    );
  }
}
