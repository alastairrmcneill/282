import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/support/theme.dart';

class YearInReviewTopBar extends StatelessWidget {
  final int index;
  final double progress;
  final int slideCount;
  final VoidCallback onClose;
  final Function(int index) onItemTapped;
  const YearInReviewTopBar({
    super.key,
    required this.index,
    required this.progress,
    required this.slideCount,
    required this.onClose,
    required this.onItemTapped,
  });

  double _fillFor(int i) {
    if (i < index) return 1;
    if (i == index) return progress;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              spacing: 4,
              children: List.generate(
                slideCount,
                (i) => Expanded(
                  child: GestureDetector(
                    onTap: () => onItemTapped(i),
                    child: Container(
                      color: Colors.transparent,
                      height: 16,
                      alignment: Alignment.center,
                      child: Container(
                        height: 3,
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: AppColors.dark.textPrimary.withAlpha(50),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: _fillFor(i),
                          child: Container(color: AppColors.dark.textPrimary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              PhosphorIconsBold.x,
              color: AppColors.dark.textPrimary,
            ),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
