class YearInReviewAvailability {
  static const int firstMonth = DateTime.december;
  static const int lastMonthOfFollowingYear = DateTime.january;

  // Dec–Jan shows the year that is ending/just ended; dev builds can always preview the current year.
  static int? reviewYear(DateTime now, {bool alwaysAvailable = false}) {
    if (now.month >= firstMonth) return now.year;
    if (now.month <= lastMonthOfFollowingYear) return now.year - 1;
    if (alwaysAvailable) return now.year;
    return null;
  }
}
