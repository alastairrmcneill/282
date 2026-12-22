import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class OtherMunrosToggle extends StatelessWidget {
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onHide;

  const OtherMunrosToggle({
    super.key,
    required this.expanded,
    required this.onExpand,
    required this.onHide,
  });

  static const _duration = Duration(milliseconds: 200);
  static const _curve = Curves.easeInOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(8);

    return AnimatedContainer(
      duration: _duration,
      curve: _curve,
      height: expanded ? 30 : 48,
      margin: EdgeInsets.only(bottom: expanded ? 8 : 0),
      decoration: BoxDecoration(
        color: expanded ? colors.surface.withAlpha(0) : colors.surface,
        border: Border.all(color: expanded ? colors.border.withAlpha(0) : colors.border, width: 1),
        borderRadius: radius,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: expanded ? null : onExpand,
          borderRadius: radius,
          child: AnimatedPadding(
            duration: _duration,
            curve: _curve,
            padding: EdgeInsets.symmetric(horizontal: expanded ? 0 : 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedDefaultTextStyle(
                  duration: _duration,
                  curve: _curve,
                  style: TextStyle(
                    fontSize: expanded ? 18 : 16,
                    fontWeight: expanded ? FontWeight.w600 : FontWeight.w400,
                    color: colors.textPrimary,
                  ),
                  child: const Text('Other Munros'),
                ),
                AnimatedSwitcher(
                  duration: _duration,
                  child: expanded
                      ? GestureDetector(
                          key: const ValueKey('hide'),
                          onTap: onHide,
                          child: Text(
                            'Hide',
                            style: TextStyle(fontSize: 14, color: colors.accent, fontWeight: FontWeight.w500),
                          ),
                        )
                      : SizedBox(
                          key: const ValueKey('chevron'),
                          width: 24,
                          child: Icon(Icons.chevron_right, size: 20, color: colors.textMuted),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
