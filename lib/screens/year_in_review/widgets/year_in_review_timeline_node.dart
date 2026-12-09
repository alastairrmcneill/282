import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class YearInReviewTimelineNode extends StatelessWidget {
  final IconData icon;
  final bool highlighted;
  const YearInReviewTimelineNode({super.key, required this.icon, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? colors.yearInReviewHighlight : colors.yearInReviewTimelineNode,
        border: highlighted ? null : Border.all(color: colors.yearInReviewAccent, width: 2),
      ),
      child: Icon(
        icon,
        size: 20,
        color: highlighted ? colors.yearInReviewOnHighlight : colors.yearInReviewAccent,
      ),
    );
  }
}
