import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_availability.dart';

RemoteConfig _config({bool enabled = true, String start = '12-01', String end = '01-31'}) => RemoteConfig(
      feedbackSurveyNumber: 0,
      latestAppVersion: '1.0.0',
      hardUpdateBuildNumber: 0,
      whatsNew: '',
      groupFilterNewIcon: false,
      yearInReviewEnabled: enabled,
      yearInReviewStart: start,
      yearInReviewEnd: end,
    );

void main() {
  group('YearInReviewAvailability', () {
    group('default window (12-01 to 01-31)', () {
      test('shows the current year from 1 December', () {
        expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 1)), 2026);
        expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 31, 23, 59)), 2026);
      });

      test('shows the previous year in January', () {
        expect(YearInReviewAvailability.reviewYear(DateTime(2027, 1, 1)), 2026);
        expect(YearInReviewAvailability.reviewYear(DateTime(2027, 1, 31, 23, 59)), 2026);
      });

      test('is hidden outside the window', () {
        expect(YearInReviewAvailability.reviewYear(DateTime(2027, 2, 1)), isNull);
        expect(YearInReviewAvailability.reviewYear(DateTime(2026, 11, 30)), isNull);
      });
    });

    test('uses a Remote Config window that wraps the new year', () {
      final config = _config(start: '11-15', end: '02-14');
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 11, 15), config: config), 2026);
      expect(YearInReviewAvailability.reviewYear(DateTime(2027, 2, 14), config: config), 2026);
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 11, 14), config: config), isNull);
      expect(YearInReviewAvailability.reviewYear(DateTime(2027, 2, 15), config: config), isNull);
    });

    test('uses a Remote Config window within one calendar year', () {
      final config = _config(start: '12-10', end: '12-31');
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 10), config: config), 2026);
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 9), config: config), isNull);
      expect(YearInReviewAvailability.reviewYear(DateTime(2027, 1, 5), config: config), isNull);
    });

    test('is hidden when disabled in Remote Config', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 5), config: _config(enabled: false)), isNull);
    });

    test('falls back to the default dates when Remote Config values are malformed', () {
      final config = _config(start: 'December', end: '13-40');
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 1), config: config), 2026);
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 11, 30), config: config), isNull);
    });

    test('is always available for dev previews, even when disabled', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 6, 1), alwaysAvailable: true), 2026);
      expect(
        YearInReviewAvailability.reviewYear(DateTime(2026, 6, 1), config: _config(enabled: false), alwaysAvailable: true),
        2026,
      );
    });

    test('dev previews still review the previous year in January', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2027, 1, 10), alwaysAvailable: true), 2026);
    });
  });
}
