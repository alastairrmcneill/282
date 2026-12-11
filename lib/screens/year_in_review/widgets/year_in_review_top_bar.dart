import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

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
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: [
          Expanded(
            child: Row(
              spacing: 4,
              children: List.generate(
                slideCount,
                (i) => Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onItemTapped(i),
                    child: Container(
                      height: 16,
                      alignment: Alignment.center,
                      child: Container(
                        height: 3,
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: colors.yearInReviewSurface,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: _fillFor(i),
                          child: Container(color: colors.yearInReviewText.withAlpha(220)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(PhosphorIconsBold.x, color: colors.yearInReviewText),
            onPressed: () {
              context.read<AppHaptics>().success();
              onClose();
            },
          ),
        ],
      ),
    );
  }
}
