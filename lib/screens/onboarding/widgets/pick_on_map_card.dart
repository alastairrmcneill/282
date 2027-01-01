import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class PickOnMapCard extends StatelessWidget {
  final VoidCallback onPressed;

  const PickOnMapCard({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.colors.accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/onboarding_map.png',
            height: 140,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pick them on a map', style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  "Quickly select the ones you have done.",
                  style: textTheme.bodyLarge?.copyWith(color: context.colors.textSubtitle),
                ),
                const SizedBox(height: 16),
                CtaButton(
                  onPressed: onPressed,
                  child: const Text('Choose my munros'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
