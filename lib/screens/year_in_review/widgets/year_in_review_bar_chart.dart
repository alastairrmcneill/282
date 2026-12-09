import 'package:flutter/widgets.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';

class YearInReviewBarChart extends StatelessWidget {
  final YearInReview yearInReview;
  const YearInReviewBarChart({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    final maxMunros = yearInReview.monthlyMunros.reduce((a, b) => a > b ? a : b);
    final indexesOfMaxMunros = yearInReview.monthlyMunros
        .asMap()
        .entries
        .where((entry) => entry.value == maxMunros)
        .map((entry) => entry.key)
        .toList();

    final monthNames = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

    return Container(
      width: double.infinity,
      height: 350,
      decoration: BoxDecoration(
        color: context.colors.yearInReviewSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.only(left: 16, right: 16, top: 32, bottom: 16),
      child: Column(
        children: [
          Expanded(
            flex: 1,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 6,
              children: yearInReview.monthlyMunros.asMap().entries.map(
                (entry) {
                  final count = entry.value;
                  final index = entry.key;
                  final month = monthNames[index];
                  final isMax = indexesOfMaxMunros.contains(index);
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        count != 0
                            ? Text(
                                '$count',
                                style: TextStyle(
                                  color: isMax
                                      ? context.colors.yearInReviewAccent
                                      : context.colors.yearInReviewTextMuted.withAlpha(100),
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : SizedBox.shrink(),
                        Flexible(
                          child: FractionallySizedBox(
                            heightFactor: count == 0 ? 0.01 : count / maxMunros,
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              decoration: BoxDecoration(
                                color: count == maxMunros
                                    ? context.colors.yearInReviewAccent
                                    : context.colors.yearInReviewAccentMuted,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(6),
                                  topRight: Radius.circular(6),
                                  bottomLeft: Radius.circular(3),
                                  bottomRight: Radius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          month,
                          style: TextStyle(
                            color: isMax
                                ? context.colors.yearInReviewText
                                : context.colors.yearInReviewTextMuted.withAlpha(100),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
