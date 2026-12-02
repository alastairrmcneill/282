import 'package:intl/intl.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewFormatters {
  static const int benNevisMeters = 1345;
  static const int everestMeters = 8849;

  static String height({required int meters, required int feet, required bool metric}) {
    return metric ? '${meters.thousandsSeparator()}m' : '${feet.thousandsSeparator()}ft';
  }

  static String everestComparison(int meters) {
    final times = meters / everestMeters;
    if (times >= 1) return "That's ${times.toStringAsFixed(1)}× the height of Everest";
    return "That's ${(times * 100).round()}% of the way up Everest";
  }

  static String duration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours == 0) return '${minutes}m';
    return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
  }

  static String monthName(int month) => DateFormat('MMMM').format(DateTime(2000, month));
  static String monthInitial(int month) => DateFormat('MMMMM').format(DateTime(2000, month));
  static String shortDate(DateTime date) => DateFormat('d MMM').format(date);
  static String shortMonthName(int month) => DateFormat('MMM').format(DateTime(2000, month));

  static String plural(int count, String singular, [String? pluralForm]) {
    return count == 1 ? singular : (pluralForm ?? '${singular}s');
  }
}
