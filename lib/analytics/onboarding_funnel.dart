import 'analytics_taxonomy.dart';

enum OnboardingStep with AnalyticsKey {
  welcome,
  progress,
  achievement,
  munroQuestion,
  bulkLog,
  signIn,
  notifications,
}

extension OnboardingFunnel on AnalyticsSource {
  /// Steps a user passes through in this flow, so step_number stays consistent across screens.
  List<OnboardingStep> steps({String? branch}) => switch (this) {
        AnalyticsSource.firstRunOnboarding => [
            OnboardingStep.welcome,
            OnboardingStep.progress,
            OnboardingStep.achievement,
            OnboardingStep.munroQuestion,
            if (branch == 'yes') ...[OnboardingStep.bulkLog, OnboardingStep.signIn, OnboardingStep.notifications],
          ],
        AnalyticsSource.inAppOnboarding => [
            OnboardingStep.munroQuestion,
            if (branch == 'yes') OnboardingStep.bulkLog,
            OnboardingStep.notifications,
          ],
      };

  Map<AnalyticsProp, Object?> stepProps(OnboardingStep step, {String? branch}) => {
        AnalyticsProp.stepNumber: steps(branch: branch).indexOf(step) + 1,
        AnalyticsProp.stepName: step,
        AnalyticsProp.source: this,
        if (branch != null) AnalyticsProp.branch: branch,
      };
}
