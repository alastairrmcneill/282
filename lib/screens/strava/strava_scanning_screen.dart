import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/onboarding/widgets/widgets.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/strava/widgets/widgets.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StravaScanningScreenArgs {
  final bool fromOnboarding;
  const StravaScanningScreenArgs({this.fromOnboarding = false});
}

class StravaScanningScreen extends StatefulWidget {
  static const String route = '/strava_scanning';

  final bool fromOnboarding;

  const StravaScanningScreen({super.key, this.fromOnboarding = false});

  @override
  State<StravaScanningScreen> createState() => _StravaScanningScreenState();
}

class _StravaScanningScreenState extends State<StravaScanningScreen> {
  bool _isSaving = false;
  late final bool _wasSignedIn;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = !context.read<AuthState>().isAnonymous;
  }

  Future<void> _saveSelectedMatches(StravaState stravaState) async {
    final authState = context.read<AuthState>();
    final munroCompletionState = context.read<MunroCompletionState>();

    // Already signed in when retrying after a failed save.
    if (authState.isAnonymous) {
      var signedIn = false;
      await OnboardingSignInBottomSheet.show(
        context,
        onSuccess: (sheetContext, _) async {
          signedIn = true;
          Navigator.of(sheetContext).pop();
        },
      );
      if (!signedIn || !mounted) return;
    }

    setState(() => _isSaving = true);

    // An existing account may already have completions.
    await munroCompletionState.loadUserMunroCompletions();
    final existingCompletions = munroCompletionState.munroCompletions;
    if (!mounted) return;

    var added = <MunroCompletion>[];
    if (munroCompletionState.status != MunroCompletionsStatus.error) {
      final completions = stravaState.selectedMatches.map((match) {
        final activity = match.stravaActivity;
        return MunroCompletion(
          munroId: match.munro.id,
          completionDate: activity.startDate,
          dateTimeCompleted: activity.startDate,
          userId: authState.currentUserId ?? '',
          completionDuration: activity.durationS == null ? null : Duration(seconds: activity.durationS!.toInt()),
          completionStartTime: TimeOfDay.fromDateTime(activity.startDate),
        );
      }).toList();

      final toAdd = completions
          .where(
            (candidate) => !existingCompletions.any(
              (logged) =>
                  logged.munroId == candidate.munroId &&
                  DateUtils.isSameDay(
                    logged.completionDate ?? logged.dateTimeCompleted,
                    candidate.completionDate ?? candidate.dateTimeCompleted,
                  ),
            ),
          )
          .toList();

      added = toAdd;
      if (toAdd.isNotEmpty) {
        await munroCompletionState.addBulkCompletions(munroCompletions: toAdd);
        if (!mounted) return;
      }
    }

    if (munroCompletionState.status == MunroCompletionsStatus.error) {
      setState(() => _isSaving = false);
      context.read<AppHaptics>().error();
      showSnackBar(context, munroCompletionState.error.message);
      return;
    }

    if (!widget.fromOnboarding) {
      Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
      return;
    }

    // The notifications step marks onboarding complete and counts these.
    context.read<BulkMunroUpdateState>().setStartingBulkMunroUpdateList = added;
    setState(() => _isSaving = false);
    Navigator.of(context).pushNamed(
      OnboardingNotificationsScreen.route,
      arguments: OnboardingNotificationsScreenArgs(fromInAppOnboarding: _wasSignedIn, branch: 'yes'),
    );
  }

  Future<void> _exit() async {
    final onboardingState = context.read<OnboardingState>();
    // Leaving mid-onboarding without saving still finishes onboarding.
    if (context.read<AuthState>().isAnonymous && !onboardingState.hasCompletedOnboarding) {
      await onboardingState.markOnboardingCompleted(branch: 'yes');
    }
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
  }

  Widget _content(StravaState stravaState) {
    switch (stravaState.scanningStatus) {
      case StravaScanningStatus.initial:
        return const Center(
          key: ValueKey('initial'),
          child: StravaScanningProgressState(
            title: 'Getting ready',
            subtitle: "We're about to check your Strava history against all 282 Munros.",
          ),
        );
      case StravaScanningStatus.loading:
        return const Center(
          key: ValueKey('loading'),
          child: StravaScanningProgressState(
            title: 'Fetching your activities',
            subtitle: 'Pulling your history from Strava…',
          ),
        );
      case StravaScanningStatus.scanning:
      case StravaScanningStatus.completed:
        final isComplete = stravaState.scanningStatus == StravaScanningStatus.completed;
        if (isComplete && stravaState.matches.isEmpty) {
          return StravaScanningEmptyState(
            key: const ValueKey('empty'),
            activitiesCount: stravaState.activities.length,
            onDone: _exit,
          );
        }
        return StravaScanningResults(
          key: const ValueKey('results'),
          isComplete: isComplete,
          onSave: () => _saveSelectedMatches(stravaState),
        );
      case StravaScanningStatus.error:
        return StravaScanningErrorState(
          key: const ValueKey('error'),
          onRetry: stravaState.startHistoricalScan,
          onExit: _exit,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Consumer<StravaState>(
              builder: (context, stravaState, child) => AnimatedSwitcher(
                duration: context.motion.slow,
                switchInCurve: context.motion.standard,
                switchOutCurve: context.motion.exit,
                child: _content(stravaState),
              ),
            ),
          ),
          if (_isSaving) const BlockingLoadingOverlay(text: 'Adding to your map…'),
        ],
      ),
    );
  }
}
