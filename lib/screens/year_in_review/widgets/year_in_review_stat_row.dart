import 'package:flutter/widgets.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewStatRow extends StatelessWidget {
  final List<Widget> children;
  const YearInReviewStatRow({super.key, required this.children});

  static const Duration _stagger = Duration(milliseconds: 120);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final (index, child) in children.indexed)
            Expanded(child: YearInReviewEntrance(delay: _stagger * index, child: child)),
        ],
      ),
    );
  }
}
