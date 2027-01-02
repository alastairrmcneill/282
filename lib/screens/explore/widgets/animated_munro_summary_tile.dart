import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/explore/widgets/munro_summary_carousel.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class AnimatedMunroSummaryTile extends StatelessWidget {
  final int? munroId;
  final ValueChanged<int> onMunroChanged;
  const AnimatedMunroSummaryTile({super.key, required this.munroId, required this.onMunroChanged});

  @override
  Widget build(BuildContext context) {
    return SlideUpReveal(
      child: munroId == null ? null : MunroSummaryCarousel(munroId: munroId!, onMunroChanged: onMunroChanged),
    );
  }
}
