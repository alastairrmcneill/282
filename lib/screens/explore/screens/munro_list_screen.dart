import 'package:two_eight_two/support/app_haptics.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:two_eight_two/screens/explore/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_route_observer.dart';

class MunroListScreen extends StatelessWidget {
  final ScrollController scrollController;
  final PanelController panelController;

  const MunroListScreen({super.key, required this.scrollController, required this.panelController});
  static const String route = '${ExploreTab.route}/munro_list';

  @override
  Widget build(BuildContext context) {
    final munroState = context.watch<MunroState>();

    return Stack(
      children: [
        SizedBox(
          width: double.infinity,
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.only(top: 40, bottom: 50, left: 15, right: 15),
            itemCount: munroState.filteredMunroList.length,
            itemBuilder: (context, index) {
              return MunroCard(munro: munroState.filteredMunroList[index]);
            },
            separatorBuilder: (context, index) => const SizedBox(height: 24),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              width: 110,
              child: ElevatedButton(
                onPressed: () {
                  context.read<AppHaptics>().success();
                  panelController.close();
                  scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                  );
                  context.read<AppRouteObserver>().updateCurrentScreen(ExploreTab.route);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.map),
                    SizedBox(width: 8),
                    Text("Map"),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
