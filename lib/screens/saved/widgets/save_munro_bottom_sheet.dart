import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/saved/widgets/widgets.dart';

class SaveMunroBottomSheet extends StatelessWidget {
  final int munroId;
  const SaveMunroBottomSheet({super.key, required this.munroId});

  static Future<void> show(BuildContext context, {required int munroId}) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.background,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
      builder: (context) => SaveMunroBottomSheet(munroId: munroId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedListState = context.watch<SavedListState>();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.5,
      ),
      child: SingleChildScrollView(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SavedMunroBottomSheetHeader(),
              Divider(height: 1, thickness: 1, color: context.colors.divider),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: SizedBox(width: double.infinity, child: const CreateNewSavedListWidget(basic: true)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  spacing: 12,
                  children: savedListState.savedLists
                      .map(
                        (e) => SaveMunroBottomSheetTile(
                          savedListState: savedListState,
                          munroId: munroId,
                          savedList: e,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
