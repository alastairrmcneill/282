import 'package:flutter/widgets.dart';

class YearInReviewStatRow extends StatelessWidget {
  final List<Widget> children;
  const YearInReviewStatRow({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children.map((child) => Expanded(child: child)).toList(),
      ),
    );
  }
}
