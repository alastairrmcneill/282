import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

class RepeatBadge extends StatelessWidget {
  const RepeatBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: context.colors.warningBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'REPEAT',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.warning),
      ),
    );
  }
}
