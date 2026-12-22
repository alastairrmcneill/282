import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideMonths extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideMonths({super.key, required this.yearInReview});

  String _monthName(int monthIndex) => DateFormat.MMMM().format(DateTime(yearInReview.year, monthIndex + 1));

  String _shortMonthName(int monthIndex) => DateFormat.MMM().format(DateTime(yearInReview.year, monthIndex + 1));

  @override
  Widget build(BuildContext context) {
    final monthly = yearInReview.monthlyMunros;
    final busiestCount = monthly.reduce((a, b) => a > b ? a : b);
    final busiestMonth = monthly.indexOf(busiestCount);
    final firstMonth = monthly.indexWhere((count) => count > 0);
    final lastMonth = monthly.lastIndexWhere((count) => count > 0);
    final activeMonths = monthly.where((count) => count > 0).length;

    return YearInReviewSlideBody(
      children: [
        const YearInReviewSlideHeader(eyebrow: 'Your busiest month'),
        const SizedBox(height: 8),
        YearInReviewHeroNumber(value: _monthName(busiestMonth)),
        const SizedBox(height: 24),
        Text(
          'You climbed $busiestCount munros in ${_monthName(busiestMonth)}',
          style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          decoration: BoxDecoration(
            color: context.colors.yearInReviewSurface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: YearInReviewMonthBars(monthlyMunros: monthly, maxBarHeight: 220, showCounts: true),
        ),
        const SizedBox(height: 24),
        YearInReviewStatRow(
          children: [
            YearInReviewStatBox(stat: '$activeMonths', label: 'Active months'),
            YearInReviewStatBox(
              stat: '${_shortMonthName(firstMonth)} - ${_shortMonthName(lastMonth)}',
              label: 'Your season',
            ),
          ],
        ),
      ],
    );
  }
}
