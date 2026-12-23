import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/widgets/pressable_scale.dart';

class ConnectWithStravaButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ConnectWithStravaButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        button: true,
        label: 'Connect with Strava',
        child: PressableScale(
          child: GestureDetector(
            onTap: onPressed,
            child: SvgPicture.asset(
              'assets/icons/btn_strava_connect_with_orange.svg',
              height: 48,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
