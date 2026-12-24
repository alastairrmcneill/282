import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/strava/widgets/strava_match_munro_tile.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

/// Live match list while scanning, then the confirmation list once complete.
class StravaScanningResults extends StatefulWidget {
  final bool isComplete;
  final VoidCallback onSave;

  const StravaScanningResults({super.key, required this.isComplete, required this.onSave});

  @override
  State<StravaScanningResults> createState() => _StravaScanningResultsState();
}

class _StravaScanningResultsState extends State<StravaScanningResults> {
  @override
  void didUpdateWidget(StravaScanningResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isComplete && !oldWidget.isComplete) context.read<AppHaptics>().success();
  }

  @override
  Widget build(BuildContext context) {
    final stravaState = context.watch<StravaState>();
    final completedMunroIds = context.read<MunroCompletionState>().completedMunroIds;
    final activitiesCount = stravaState.activities.length;
    final scannedCount = stravaState.activitiesScannedCount;
    final matchCount = stravaState.matches.length;
    final selectedCount = stravaState.selectedMatches.length;
    final progress = activitiesCount > 0 ? scannedCount / activitiesCount : 0.0;
    final textTheme = Theme.of(context).textTheme;
    final mutedStyle = textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 32),
      child: Column(
        children: [
          Row(
            children: [
              SvgPicture.asset('assets/icons/strava_solid.svg', width: 18, height: 18),
              const SizedBox(width: 8),
              Text(widget.isComplete ? 'Your Strava history' : 'Reading your Strava history'),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$matchCount',
                style: textTheme.headlineLarge?.copyWith(
                  color: context.colors.accent,
                  fontSize: 72,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Munro${matchCount == 1 ? '' : 's'}', style: textTheme.titleLarge),
                    Text(widget.isComplete ? 'found' : 'found so far', style: textTheme.titleLarge),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: context.colors.middleGrey,
            color: context.colors.accent,
            borderRadius: BorderRadius.circular(100),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${scannedCount.thousandsSeparator()} of ${activitiesCount.thousandsSeparator()} activities',
                style: mutedStyle,
              ),
              Text('${(progress * 100).toStringAsFixed(0)}%', style: mutedStyle),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView(
              children: [
                for (final match in stravaState.matches)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StravaMatchMunroTile(
                      munroMatch: match,
                      isSelected: stravaState.selectedMatches.contains(match),
                      isRepeat: completedMunroIds.contains(match.munro.id),
                      onSelected: (_) => stravaState.toggleMatchSelection(match),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CtaButton(
            disabled: !widget.isComplete || selectedCount == 0,
            height: 56,
            onPressed: widget.onSave,
            child: Text(
              !widget.isComplete
                  ? 'Scanning…'
                  : selectedCount == 0
                  ? 'Select Munros to add'
                  : 'Add $selectedCount to my map',
            ),
          ),
          const SizedBox(height: 16),
          const PoweredByStravaLogo(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
