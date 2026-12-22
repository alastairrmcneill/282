import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class SavedMunroBottomSheetHeader extends StatelessWidget {
  const SavedMunroBottomSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Save to...',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          IconButton(
            onPressed: () {
              context.read<AppHaptics>().success();
              Navigator.pop(context);
            },
            icon: Icon(
              PhosphorIconsRegular.x,
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
