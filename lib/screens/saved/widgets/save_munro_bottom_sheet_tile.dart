import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';

class SaveMunroBottomSheetTile extends StatelessWidget {
  final SavedListState savedListState;
  final int munroId;
  final SavedList savedList;
  const SaveMunroBottomSheetTile({
    super.key,
    required this.savedListState,
    required this.munroId,
    required this.savedList,
  });

  @override
  Widget build(BuildContext context) {
    final isSaved = savedList.munroIds.contains(munroId);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
      child: Card(
        color: isSaved ? Colors.green.withOpacity(0.1) : null,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: isSaved ? Colors.green : context.colors.textMuted.withOpacity(0.5),
            width: isSaved ? 1 : 0.5,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () async {
            context.read<AppHaptics>().light();

            if (isSaved) {
              await savedListState.removeMunroFromSavedList(
                savedList: savedList,
                munroId: munroId,
              );
            } else {
              await savedListState.addMunroToSavedList(
                savedList: savedList,
                munroId: munroId,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
            child: Row(
              children: [
                Icon(
                  PhosphorIconsRegular.listDashes,
                  color: context.colors.textMuted,
                ),
                const SizedBox(width: 15),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        savedList.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${savedList.munroIds.length} munro${savedList.munroIds.length == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (isSaved)
                  Padding(
                    padding: const EdgeInsets.only(left: 15),
                    child: Icon(
                      PhosphorIconsRegular.check,
                      color: Colors.green,
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
