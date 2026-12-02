import 'package:two_eight_two/models/models.dart';

class YearInReviewAvailability {
  // Returns the year to review if today is inside the Remote Config window, otherwise null.
  // Dev builds pass alwaysAvailable so the current year can be previewed at any time.
  static int? reviewYear(DateTime now, {RemoteConfig? config, bool alwaysAvailable = false}) {
    final year = _windowYear(now, config ?? RemoteConfig.defaultConfig);
    if (year != null) return year;
    return alwaysAvailable ? now.year : null;
  }

  static int? _windowYear(DateTime now, RemoteConfig config) {
    if (!config.yearInReviewEnabled) return null;

    final start = _parse(config.yearInReviewStart) ?? _parse(RemoteConfig.defaultYearInReviewStart)!;
    final end = _parse(config.yearInReviewEnd) ?? _parse(RemoteConfig.defaultYearInReviewEnd)!;
    final today = (now.month, now.day);

    if (_compare(start, end) <= 0) {
      return _compare(today, start) >= 0 && _compare(today, end) <= 0 ? now.year : null;
    }

    // Wraps past 31 Dec, e.g. 12-01 → 01-31.
    if (_compare(today, start) >= 0) return now.year;
    if (_compare(today, end) <= 0) return now.year - 1;
    return null;
  }

  static (int, int)? _parse(String value) {
    final parts = value.trim().split('-');
    if (parts.length != 2) return null;
    final month = int.tryParse(parts[0]);
    final day = int.tryParse(parts[1]);
    if (month == null || day == null || month < 1 || month > 12 || day < 1 || day > 31) return null;
    return (month, day);
  }

  static int _compare((int, int) a, (int, int) b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2);
}
