import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/widgets.dart';

/// Lays out a slide's content and staggers each child into view.
class YearInReviewSlideBody extends StatelessWidget {
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  const YearInReviewSlideBody({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  static const Duration _stagger = Duration(milliseconds: 90);

  @override
  Widget build(BuildContext context) {
    var index = 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          for (final child in children)
            // Spacers don't take a slot so the stagger stays even
            child is SizedBox ? child : YearInReviewEntrance(delay: _stagger * index++, child: child),
        ],
      ),
    );
  }
}
