import 'package:flutter/widgets.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewSlideMonths extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewSlideMonths({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final maxMunros = yearInReview.monthlyMunros.reduce((a, b) => a > b ? a : b);
    final busiestMonth = yearInReview.monthlyMunros.indexWhere((count) => count == maxMunros);
    final monthsWithMunro = yearInReview.monthlyMunros.where((count) => count > 0).length;
    final firstMonth = yearInReview.monthlyMunros.indexWhere((count) => count > 0);
    final lastMonth = yearInReview.monthlyMunros.lastIndexWhere((count) => count > 0);

    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'YOUR BUSIEST MONTH',
            style: AppTextStyles.yearInReviewEyebrow.copyWith(color: context.colors.yearInReviewAccent),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 12,
              children: [
                Text(
                  monthNames[busiestMonth],
                  style: AppTextStyles.yearInReviewIntroYear
                      .copyWith(color: context.colors.yearInReviewAccent, fontSize: 80),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'You climbed $maxMunros munros in ${monthNames[busiestMonth]}',
            style: AppTextStyles.yearInReviewSubtitle.copyWith(color: context.colors.yearInReviewTextMuted),
          ),
          const SizedBox(height: 24),
          YearInReviewBarChart(yearInReview: yearInReview),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 12,
            children: [
              Expanded(
                child: YearInReviewStatBox(
                  stat: '$monthsWithMunro',
                  label: 'Active months',
                ),
              ),
              Expanded(
                child: YearInReviewStatBox(
                  stat: '${monthNames[firstMonth].substring(0, 3)} - ${monthNames[lastMonth].substring(0, 3)}',
                  label: 'Your season',
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
