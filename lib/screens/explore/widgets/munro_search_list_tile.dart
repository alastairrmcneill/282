import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/explore/widgets/widgets.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/support/app_haptics.dart';

class MunroSearchListTile extends StatelessWidget {
  final Munro munro;
  const MunroSearchListTile({super.key, required this.munro});

  @override
  Widget build(BuildContext context) {
    final settingsState = context.read<SettingsState>();

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(munro.name),
      subtitle: Row(
        children: [
          Text(
            "${munro.area} · ${settingsState.metricHeight ? "${munro.meters}m" : "${munro.feet}ft"} · ",
          ),
          MunroRatingText(munro: munro, showReviewCount: false)
        ],
      ),
      visualDensity: VisualDensity.comfortable,
      onTap: () {
        context.read<AppHaptics>().selection();

        Navigator.of(context).pushNamed(MunroScreen.route, arguments: MunroScreenArgs(munro: munro));
      },
    );
  }
}
