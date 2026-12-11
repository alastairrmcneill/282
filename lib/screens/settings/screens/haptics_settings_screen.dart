import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/option_list_tile.dart';

class HapticsSettingsScreen extends StatelessWidget {
  static const String route = '${SettingsScreen.route}/haptics';
  const HapticsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsState = context.watch<SettingsState>();
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Haptic feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Haptic feedback', style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Choose how the app provides haptic feedback on your device.',
              style: textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
            ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  OptionListTile(
                    title: 'On',
                    value: true,
                    groupValue: settingsState.hapticsEnabled,
                    onChanged: (value) => settingsState.setHapticsEnabled(value),
                  ),
                  Divider(indent: 15, endIndent: 15),
                  OptionListTile(
                    title: 'Off',
                    value: false,
                    groupValue: settingsState.hapticsEnabled,
                    onChanged: (value) => settingsState.setHapticsEnabled(value),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
