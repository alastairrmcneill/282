import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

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

  Future<void> _toggleSaved(BuildContext context, bool isSaved) async {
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
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = savedList.munroIds.contains(munroId);

    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: isSaved ? colors.accent.withValues(alpha: 0.12) : colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: isSaved ? colors.accent : colors.border, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await _toggleSaved(context, isSaved);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(savedList.name, style: textTheme.titleMedium),
                    Text(
                      '${savedList.munroIds.length} munro${savedList.munroIds.length == 1 ? '' : 's'}',
                      style: textTheme.bodyMedium?.copyWith(color: colors.textSubtitle),
                    ),
                  ],
                ),
              ),
              CustomCheckbox(
                value: isSaved,
                onChanged: (value) async {
                  await _toggleSaved(context, isSaved);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
