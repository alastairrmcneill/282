import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/models/models.dart';

void main() {
  group('YearInReviewCommunity', () {
    group('fromJSON', () {
      test('should parse all fields', () {
        // Arrange
        final json = {
          YearInReviewCommunityFields.totalMunrosClimbed: 1500,
          YearInReviewCommunityFields.percentile: 72,
          YearInReviewCommunityFields.climberCount: 340,
          YearInReviewCommunityFields.mostClimbedMunroId: 12,
        };

        // Act
        final community = YearInReviewCommunity.fromJSON(json);

        // Assert
        expect(community.totalMunrosClimbed, 1500);
        expect(community.percentile, 72);
        expect(community.climberCount, 340);
        expect(community.mostClimbedMunroId, 12);
      });

      test('should convert numeric totals returned as doubles', () {
        // Arrange
        final json = {
          YearInReviewCommunityFields.totalMunrosClimbed: 1500.0,
          YearInReviewCommunityFields.climberCount: 340.0,
        };

        // Act
        final community = YearInReviewCommunity.fromJSON(json);

        // Assert
        expect(community.totalMunrosClimbed, 1500);
        expect(community.climberCount, 340);
      });

      test('should handle missing optional fields', () {
        // Arrange
        final json = {YearInReviewCommunityFields.totalMunrosClimbed: 0};

        // Act
        final community = YearInReviewCommunity.fromJSON(json);

        // Assert
        expect(community.percentile, isNull);
        expect(community.climberCount, 0);
        expect(community.mostClimbedMunroId, isNull);
      });
    });
  });

  group('YearInReviewArea', () {
    YearInReviewArea buildArea({required int newThisYear, required int total, required int areaTotal}) =>
        YearInReviewArea(
          name: 'Cairngorms',
          munrosClimbedThisYear: newThisYear,
          newMunrosThisYear: newThisYear,
          munrosClimbedTotal: total,
          areaTotal: areaTotal,
        );

    test('munrosClimbedBefore should be total minus new munros this year', () {
      final area = buildArea(newThisYear: 3, total: 10, areaTotal: 18);

      expect(area.munrosClimbedBefore, 7);
    });

    test('completedThisYear should be true when area was finished this year', () {
      final area = buildArea(newThisYear: 2, total: 18, areaTotal: 18);

      expect(area.completedThisYear, true);
    });

    test('completedThisYear should be false when area was finished in a previous year', () {
      final area = buildArea(newThisYear: 0, total: 18, areaTotal: 18);

      expect(area.completedThisYear, false);
    });

    test('completedThisYear should be false when area is incomplete', () {
      final area = buildArea(newThisYear: 2, total: 17, areaTotal: 18);

      expect(area.completedThisYear, false);
    });
  });

  group('YearInReviewOverlayIntent', () {
    test('should have a dedupe key unique to the year', () {
      expect(const YearInReviewOverlayIntent(year: 2026).dedupeKey, 'year_in_review:2026');
      expect(
        const YearInReviewOverlayIntent(year: 2026).dedupeKey,
        isNot(const YearInReviewOverlayIntent(year: 2027).dedupeKey),
      );
    });
  });
}
