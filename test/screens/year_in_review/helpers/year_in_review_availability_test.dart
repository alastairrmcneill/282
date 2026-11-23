import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/screens/year_in_review/helpers/year_in_review_availability.dart';

void main() {
  group('YearInReviewAvailability', () {
    test('shows the current year in December', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 12, 1)), 2026);
    });

    test('shows the previous year in January', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2027, 1, 31)), 2026);
    });

    test('is hidden outside the window', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 2, 1)), isNull);
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 11, 30)), isNull);
    });

    test('is always available for dev previews', () {
      expect(YearInReviewAvailability.reviewYear(DateTime(2026, 6, 1), alwaysAvailable: true), 2026);
    });
  });
}
