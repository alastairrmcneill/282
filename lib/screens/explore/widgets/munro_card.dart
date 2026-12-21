import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/explore/widgets/widgets.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class MunroCard extends StatelessWidget {
  final Munro munro;
  const MunroCard({super.key, required this.munro});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      scale: 0.98,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: GestureDetector(
          onTap: () {
            context.read<AppHaptics>().selection();

            Navigator.of(context).pushNamed(
              MunroScreen.route,
              arguments: MunroScreenArgs(
                munro: munro,
                heroTag: 'munro_${munro.id}-list',
              ),
            );
          },
          child: SizedBox(
            width: double.infinity,
            height: 250,
            child: MunroHeroImage(
              tag: 'munro_${munro.id}-list',
              content: MunroHeroContent(
                imageUrl: munro.pictureURL,
                titleBottom: 16,
                title: MunroCardTitleText(munro: munro),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
