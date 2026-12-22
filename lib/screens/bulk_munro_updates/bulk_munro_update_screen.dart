import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/bulk_munro_updates/widgets/widgets.dart';
import 'package:two_eight_two/screens/explore/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';

enum MunroListViewMode { list, map }

class BulkMunroUpdateScreen extends StatefulWidget {
  static const String route = '/bulk_munro_update';
  const BulkMunroUpdateScreen({super.key});

  @override
  State<BulkMunroUpdateScreen> createState() => _BulkMunroUpdateScreenState();
}

class _BulkMunroUpdateScreenState extends State<BulkMunroUpdateScreen> {
  final FocusNode searchFocusNode = FocusNode();
  MunroListViewMode _viewMode = MunroListViewMode.list;

  @override
  void initState() {
    super.initState();
    context.read<AppFlagsRepository>().setShowBulkMunroDialog(false);
  }

  @override
  Widget build(BuildContext context) {
    final munroState = context.watch<MunroState>();
    final munroCompletionState = context.watch<MunroCompletionState>();
    final bulkMunroUpdateState = context.watch<BulkMunroUpdateState>();

    final Widget segmentedButton = UnconstrainedBox(
      child: SizedBox(
        width: 88,
        height: 44,
        child: SegmentedButton<MunroListViewMode>(
          showSelectedIcon: false,
          style: ButtonStyle(
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) return null;
              return Theme.of(context).scaffoldBackgroundColor;
            }),
          ),
          segments: const [
            ButtonSegment(
              value: MunroListViewMode.list,
              label: SizedBox.square(
                dimension: 44,
                child: Center(child: Icon(PhosphorIconsRegular.listBullets, size: 20)),
              ),
            ),
            ButtonSegment(
              value: MunroListViewMode.map,
              label: SizedBox.square(
                dimension: 44,
                child: Center(child: Icon(PhosphorIconsRegular.mapTrifold, size: 20)),
              ),
            ),
          ],
          selected: {_viewMode},
          onSelectionChanged: (newValue) => setState(() => _viewMode = newValue.first),
        ),
      ),
    );

    final listItems = <Widget>[
      const SizedBox(height: 5),
      Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            "Select munros you've already completed. Dates will default to today unless you specify otherwise.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
          ),
        ),
      ),
      ...munroState.bulkMunroUpdateList.map((Munro munro) => BulkMunroUpdateListTile(munro: munro)),
      const SizedBox(height: 10),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Past Summits'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: SizedBox(
              height: 36,
              child: FilledButton(
                style: ButtonStyle(
                  minimumSize: WidgetStateProperty.all(const Size(80, 40)),
                  padding: WidgetStateProperty.all(EdgeInsets.symmetric(horizontal: 10, vertical: 0)),
                  backgroundColor: WidgetStateProperty.all(context.colors.accent),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                ),
                onPressed: () {
                  final haptics = context.read<AppHaptics>()..medium();
                  final countBefore = munroCompletionState.munroCompletions.length;
                  Navigator.pop(context);

                  munroCompletionState
                      .addBulkCompletions(
                    munroCompletions: bulkMunroUpdateState.addedMunroCompletions,
                  )
                      .then((_) {
                    if (munroCompletionState.munroCompletions.length > countBefore) {
                      haptics.success();
                    } else {
                      haptics.error();
                    }
                  });
                },
                child: Text("Add (${bulkMunroUpdateState.addedMunroCompletions.length})"),
              ),
            ),
          ),
        ],
      ),
      body: _viewMode == MunroListViewMode.list
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppSearchBar(
                          focusNode: searchFocusNode,
                          icon: PhosphorIconsRegular.magnifyingGlass,
                          hintText: "Search munros...",
                          onSearchTap: () {},
                          onChanged: (value) {
                            munroState.setBulkMunroUpdateFilterString = value;
                          },
                          onClear: () {
                            munroState.setBulkMunroUpdateFilterString = '';
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      segmentedButton,
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: ListView.separated(
                      itemCount: listItems.length,
                      itemBuilder: (context, index) => listItems[index],
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                    ),
                  ),
                ),
              ],
            )
          : Stack(
              children: [
                const BulkMunroMapScreen(),
                Positioned(
                  top: 8,
                  right: 15,
                  child: segmentedButton,
                ),
              ],
            ),
    );
  }
}
