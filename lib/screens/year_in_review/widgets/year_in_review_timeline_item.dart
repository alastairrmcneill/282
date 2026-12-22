import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

class YearInReviewTimelineItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;
  final Widget? footer;
  final bool highlighted;
  const YearInReviewTimelineItem({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.subtitle,
    this.footer,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        YearInReviewTimelineNode(icon: icon, highlighted: highlighted),
        Expanded(
          child: YearInReviewTimelineCard(
            label: label,
            title: title,
            subtitle: subtitle,
            footer: footer,
            highlighted: highlighted,
          ),
        ),
      ],
    );
  }
}
