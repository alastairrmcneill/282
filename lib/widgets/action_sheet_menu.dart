import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/widgets/sheet_drag_handle.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';

class ActionMenuItems {
  final String title;
  final bool isDestructive;
  final VoidCallback onPressed;

  ActionMenuItems({
    required this.title,
    required this.onPressed,
    this.isDestructive = false,
  });
}

void showActionSheet(BuildContext context, List<ActionMenuItems> items) {
  if (Platform.isIOS) {
    _showIOSActionSheet(context, items);
  } else {
    _showAndroidBottomSheet(context, items);
  }
}

void _tapHaptic(BuildContext context, ActionMenuItems item) {
  final haptics = context.read<AppHaptics>();
  if (item.isDestructive) {
    haptics.warning();
  } else {
    haptics.selection();
  }
}

void _showIOSActionSheet(BuildContext context, List<ActionMenuItems> items) {
  showCupertinoModalPopup(
    context: context,
    builder: (BuildContext context) => CupertinoActionSheet(
      actions: items
          .map(
            (item) => CupertinoActionSheetAction(
              onPressed: () {
                _tapHaptic(context, item);
                Navigator.pop(context);
                item.onPressed();
              },
              isDestructiveAction: item.isDestructive,
              child: Text(item.title),
            ),
          )
          .toList(),
      cancelButton: CupertinoActionSheetAction(
        onPressed: () {
          Navigator.pop(context);
        },
        child: const Text('Cancel'),
      ),
    ),
  );
}

void _showAndroidBottomSheet(BuildContext context, List<ActionMenuItems> items) {
  showModalBottomSheet(
    context: context,
    builder: (BuildContext context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetDragHandle(),
          ...items.map(
            (item) => ListTile(
              leading: item.isDestructive ? const Icon(Icons.delete, color: Colors.red) : null,
              title: Text(item.title),
              onTap: () {
                _tapHaptic(context, item);
                Navigator.pop(context);
                item.onPressed();
              },
            ),
          ),
        ],
      ),
    ),
  );
}
