import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/screens.dart';

class FindFriendsIconButton extends StatelessWidget {
  const FindFriendsIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        context.read<AppHaptics>().success();
        Navigator.of(context).pushNamed(UserSearchScreen.route);
      },
      icon: const Icon(
        CupertinoIcons.search,
        size: 22,
      ),
    );
  }
}
