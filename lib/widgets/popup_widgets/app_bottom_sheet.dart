import 'package:material_ui/material_ui.dart';

import 'package:two_eight_two/widgets/widgets.dart';

/// Standard bottom sheet frame: drag handle, height cap, side padding,
/// min-size column. Use instead of repeating the
/// ConstrainedBox/Padding/Column/SheetDragHandle boilerplate per sheet.
class AppBottomSheet extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const AppBottomSheet({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 15),
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Shows [builder] as a modal bottom sheet with the app's standard
/// scroll-controlled config (shape/background come from [BottomSheetThemeData]).
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: builder,
  );
}
