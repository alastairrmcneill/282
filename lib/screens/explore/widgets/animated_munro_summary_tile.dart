import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/explore/widgets/munro_summary_tile.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class AnimatedMunroSummaryTile extends StatelessWidget {
  final int? munroId;
  const AnimatedMunroSummaryTile({super.key, required this.munroId});

  @override
  Widget build(BuildContext context) {
    return SlideUpReveal(child: munroId == null ? null : MunroSummaryTile(munroId: munroId));
  }
}
