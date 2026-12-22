import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:two_eight_two/repos/repos.dart';

void main() {
  late AppFlagsRepository appFlagsRepository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    appFlagsRepository = AppFlagsRepository(await SharedPreferences.getInstance());
  });

  group('AppFlagsRepository', () {
    group('Year in review prompt', () {
      test('should default to not shown', () {
        expect(appFlagsRepository.hasShownYearInReviewPrompt(2026), false);
      });

      test('should be shown once set', () async {
        // Act
        await appFlagsRepository.setShownYearInReviewPrompt(2026);

        // Assert
        expect(appFlagsRepository.hasShownYearInReviewPrompt(2026), true);
      });

      test('should track each year independently', () async {
        // Act
        await appFlagsRepository.setShownYearInReviewPrompt(2026);

        // Assert
        expect(appFlagsRepository.hasShownYearInReviewPrompt(2025), false);
        expect(appFlagsRepository.hasShownYearInReviewPrompt(2027), false);
      });
    });
  });
}
