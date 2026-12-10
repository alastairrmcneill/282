import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/support/theme.dart';

class SliverAppBarButtonItem {
  final Widget icon;
  final VoidCallback? onPressed;

  const SliverAppBarButtonItem({
    required this.icon,
    this.onPressed,
  });
}

class SliverAppBarMultiButton extends StatelessWidget {
  final List<SliverAppBarButtonItem> buttons;
  final double spacing;
  final EdgeInsets padding;

  const SliverAppBarMultiButton({
    super.key,
    required this.buttons,
    this.spacing = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  });

  @override
  Widget build(BuildContext context) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Material(
          color: Colors.black.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            height: 40,
            child: Padding(
              padding: padding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: spacing,
                children: buttons.map((button) {
                  return InkWell(
                    customBorder: const CircleBorder(),
                    onTap: button.onPressed,
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: IconTheme(
                          data: IconThemeData(
                            color: AppColors.light.surface,
                            size: 20,
                          ),
                          child: button.icon,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
