import 'package:two_eight_two/analytics/analytics.dart';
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
  late final StravaState _stravaState;
  late StravaScanningStatus _lastStatus;

  String get _source {
    if (!widget.fromOnboarding) return AnalyticsSource.dialog;
    return _wasSignedIn ? AnalyticsSource.inAppOnboarding : AnalyticsSource.firstRunOnboarding;
  }

  void _track(String event, [Map<String, Object?> props = const {}]) {
    context.read<Analytics>().track(event, props: {AnalyticsProp.source: _source, ...props});
  }

  void _onScanChanged() {
    final status = _stravaState.scanningStatus;
    if (status == _lastStatus) return;
    _lastStatus = status;
    if (status != StravaScanningStatus.completed && status != StravaScanningStatus.error) return;
    _track(AnalyticsEvent.stravaScanFinished, {
      AnalyticsProp.status: status.name,
      AnalyticsProp.activityCount: _stravaState.activities.length,
      AnalyticsProp.matchCount: _stravaState.matches.length,
    });
  }

  @override
  void initState() {
    super.initState();
    _wasSignedIn = !context.read<AuthState>().isAnonymous;
    _stravaState = context.read<StravaState>();
    _lastStatus = _stravaState.scanningStatus;
    _stravaState.addListener(_onScanChanged);

    if (widget.fromOnboarding) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _track(AnalyticsEvent.onboardingScreenViewed, {
          AnalyticsProp.stepNumber: _wasSignedIn ? 3 : 4,
          AnalyticsProp.stepName: 'strava_scan',
          AnalyticsProp.branch: AnalyticsBranch.strava,
        });
      });
    }
  }

  @override
  void dispose() {
    _stravaState.removeListener(_onScanChanged);
    super.dispose();
  }

  Future<void> _saveSelectedMatches(StravaState stravaState) async {
    final authState = context.read<AuthState>();
    final munroCompletionState = context.read<MunroCompletionState>();

    final matchProps = {
      AnalyticsProp.matchCount: stravaState.matches.length,
      AnalyticsProp.selectedMunroCount: stravaState.selectedMatches.length,
    };
    _track(AnalyticsEvent.stravaScanSaveTapped, matchProps);

    final signedIn = await OnboardingSignInBottomSheet.ensureSignedIn(context);
    if (!signedIn || !mounted) return;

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
          completionDuration: activity.duration,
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

    _track(AnalyticsEvent.stravaScanSaved, {...matchProps, AnalyticsProp.munroCompletionsAdded: added.length});

    if (!widget.fromOnboarding) {
      Navigator.of(context).pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
      return;
    }

    // The notifications step marks onboarding complete and counts these.
    final bulkState = context.read<BulkMunroUpdateState>()..setStartingBulkMunroUpdateList = [];
    added.forEach(bulkState.addMunroCompleted);
    setState(() => _isSaving = false);
    Navigator.of(context).pushNamed(
      OnboardingNotificationsScreen.route,
      arguments: OnboardingNotificationsScreenArgs(fromInAppOnboarding: _wasSignedIn, branch: AnalyticsBranch.strava),
    );
  }

  Future<void> _exit() async {
    final onboardingState = context.read<OnboardingState>();
    _track(AnalyticsEvent.stravaScanExited, {AnalyticsProp.status: _stravaState.scanningStatus.name});

    if (widget.fromOnboarding && _wasSignedIn) {
      _track(AnalyticsEvent.onboardingCompleted, {
        AnalyticsProp.branch: AnalyticsBranch.strava,
        AnalyticsProp.munrosLogged: 0,
      });
    }

    // Leaving mid-onboarding without saving still finishes onboarding.
    if (context.read<AuthState>().isAnonymous && !onboardingState.hasCompletedOnboarding) {
      await onboardingState.markOnboardingCompleted(branch: AnalyticsBranch.strava);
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
