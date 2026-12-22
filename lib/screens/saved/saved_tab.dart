import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/saved/widgets/widgets.dart';
import 'package:two_eight_two/support/app_route_observer.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class SavedTab extends StatefulWidget {
  const SavedTab({super.key});
  static const String route = '/saved_tab';

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  @override
  void initState() {
    context.read<AppRouteObserver>().updateCurrentScreen(SavedTab.route);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Munros'),
      ),
      body: Consumer<SavedListState>(
        builder: (context, savedListState, child) {
          switch (savedListState.status) {
            case SavedListStatus.loading:
              return const LoadingWidget(text: "Loading saved lists...");
            case SavedListStatus.error:
              return CenterText(text: savedListState.error.message);
            default:
              return _buildScreen(context, savedListState: savedListState);
          }
        },
      ),
    );
  }

  Widget _buildScreen(BuildContext context, {required SavedListState savedListState}) {
    final isEmpty = savedListState.savedLists.isEmpty;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: [
        CupertinoSliverRefreshControl(
          onRefresh: () async {
            context.read<AppHaptics>().light();
            await savedListState.readUserSavedLists(isRefresh: true);
          },
        ),
        if (isEmpty)
          const SliverFillRemaining(hasScrollBody: false, child: EmptySavedListScreen())
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            sliver: SliverList.separated(
              itemCount: savedListState.savedLists.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return CreateNewSavedListWidget();
                }

                final savedList = savedListState.savedLists[index - 1];
                return SavedListTile(savedList: savedList);
              },
            ),
          ),
      ],
    );
  }
}
