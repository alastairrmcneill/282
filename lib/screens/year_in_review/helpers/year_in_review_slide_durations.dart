import 'package:two_eight_two/screens/notifiers.dart';

class YearInReviewSlideDurations {
  // Busier slides get longer so there's time to read them.
  static Duration of(YearInReviewSlide slide) => switch (slide) {
        YearInReviewSlide.intro => const Duration(seconds: 5),
        YearInReviewSlide.areas ||
        YearInReviewSlide.highlights ||
        YearInReviewSlide.community ||
        YearInReviewSlide.summary =>
          const Duration(seconds: 8),
        _ => const Duration(seconds: 6),
      };
}
