import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/year_in_review/widgets/year_in_review_story_progress.dart';

class YearInReviewTopBar extends StatelessWidget {
  final int slideCount;
  final int currentIndex;
  final Animation<double> progress;
  final VoidCallback onClose;

  const YearInReviewTopBar({
    super.key,
    required this.slideCount,
    required this.currentIndex,
    required this.progress,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: slideCount > 1
                ? YearInReviewStoryProgress(count: slideCount, currentIndex: currentIndex, progress: progress)
                : const SizedBox.shrink(),
          ),
          IconButton(
            onPressed: onClose,
            icon: Icon(PhosphorIconsBold.x, color: context.colors.storyText),
          ),
        ],
      ),
    );
  }
}
