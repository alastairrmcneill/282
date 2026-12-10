import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/analytics/analytics.dart';

void main() {
  group('AnalyticsKey.wireName', () {
    test('converts identifiers to snake_case', () {
      expect(AnalyticsEvent.walkHighlandsMunroLinkClicked.wireName, 'walk_highlands_munro_link_clicked');
      expect(AnalyticsEvent.signUp.wireName, 'sign_up');
      expect(AnalyticsProp.munroId.wireName, 'munro_id');
      expect(AnalyticsSource.firstRunOnboarding.wireName, 'first_run_onboarding');
      expect(OnboardingStep.munroQuestion.wireName, 'munro_question');
    });

    test('honours explicit wire names', () {
      expect(AnalyticsProp.created.wireName, r'$created');
    });

    test('every event and prop has a unique wire name', () {
      final events = AnalyticsEvent.values.map((e) => e.wireName).toList();
      final props = AnalyticsProp.values.map((e) => e.wireName).toList();
      expect(events.toSet().length, events.length);
      expect(props.toSet().length, props.length);
    });
  });

  group('MixpanelAnalytics.serialize', () {
    test('uses wire names for keys and enum values, and drops nulls', () {
      final result = MixpanelAnalytics.serialize({
        AnalyticsProp.surface: AnalyticsSurface.munroAppBar,
        AnalyticsProp.munroId: 12,
        AnalyticsProp.source: null,
        AnalyticsProp.created: DateTime.utc(2026, 1, 2, 3, 4, 5),
      });

      expect(result, {
        'surface': 'munro_app_bar',
        'munro_id': 12,
        r'$created': '2026-01-02T03:04:05.000Z',
      });
    });

    test('handles null props', () {
      expect(MixpanelAnalytics.serialize(null), isEmpty);
    });
  });

  group('OnboardingFunnel.stepProps', () {
    int stepNumber(AnalyticsSource flow, OnboardingStep step, {String? branch}) =>
        flow.stepProps(step, branch: branch)[AnalyticsProp.stepNumber] as int;

    test('first-run flow numbers steps in order', () {
      const flow = AnalyticsSource.firstRunOnboarding;
      expect(stepNumber(flow, OnboardingStep.welcome), 1);
      expect(stepNumber(flow, OnboardingStep.munroQuestion), 4);
      expect(stepNumber(flow, OnboardingStep.bulkLog, branch: 'yes'), 5);
      expect(stepNumber(flow, OnboardingStep.signIn, branch: 'yes'), 6);
      expect(stepNumber(flow, OnboardingStep.notifications, branch: 'yes'), 7);
    });

    test('in-app flow numbering depends on branch', () {
      const flow = AnalyticsSource.inAppOnboarding;
      expect(stepNumber(flow, OnboardingStep.munroQuestion), 1);
      expect(stepNumber(flow, OnboardingStep.bulkLog, branch: 'yes'), 2);
      expect(stepNumber(flow, OnboardingStep.notifications, branch: 'yes'), 3);
      expect(stepNumber(flow, OnboardingStep.notifications, branch: 'no'), 2);
    });

    test('includes step, source and branch', () {
      expect(
        AnalyticsSource.inAppOnboarding.stepProps(OnboardingStep.bulkLog, branch: 'yes'),
        {
          AnalyticsProp.stepNumber: 2,
          AnalyticsProp.stepName: OnboardingStep.bulkLog,
          AnalyticsProp.source: AnalyticsSource.inAppOnboarding,
          AnalyticsProp.branch: 'yes',
        },
      );
    });

    test('omits branch when not yet chosen', () {
      expect(
        AnalyticsSource.firstRunOnboarding.stepProps(OnboardingStep.welcome).containsKey(AnalyticsProp.branch),
        isFalse,
      );
    });
  });
}
