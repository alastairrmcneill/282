import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class StartFromZeroCard extends StatelessWidget {
  final VoidCallback onPressed;

  const StartFromZeroCard({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Not climbed one yet?', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Start with a clean map and all 282 to go.',
              style: textTheme.bodyLarge?.copyWith(color: context.colors.textSubtitle),
            ),
            const SizedBox(height: 16),
            CtaButton(
              backgroundColor: context.colors.background,
              foregroundColor: context.colors.textPrimary,
              borderColor: context.colors.middleGrey,
              onPressed: onPressed,
              child: const Text("I'm starting from zero"),
            ),
          ],
        ),
      ),
    );
  }
}
