import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class SelectableMunroCard extends StatelessWidget {
  final String name;
  final Widget subtitle;
  final bool selected;
  final VoidCallback onToggle;

  const SelectableMunroCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: selected ? context.colors.accent : context.colors.border, width: 0.5),
        borderRadius: radius,
      ),
      color: selected ? context.colors.accent.withValues(alpha: 0.05) : Theme.of(context).cardColor,
      child: InkWell(
        onTap: () {
          context.read<AppHaptics>().light();
          onToggle();
        },
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w400)),
                    const SizedBox(height: 6),
                    subtitle,
                  ],
                ),
              ),
            ),
            CustomCheckbox(size: 22, value: selected, onChanged: (_) => onToggle()),
          ],
        ),
      ),
    );
  }
}
