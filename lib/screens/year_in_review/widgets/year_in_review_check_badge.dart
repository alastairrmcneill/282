import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewCheckBadge extends StatelessWidget {
  const YearInReviewCheckBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.yearInReviewHighlight,
        boxShadow: [BoxShadow(color: context.colors.yearInReviewBadgeRing, spreadRadius: 6)],
      ),
      child: Icon(PhosphorIconsBold.check, size: 24, color: context.colors.yearInReviewOnHighlight),
    );
  }
}
