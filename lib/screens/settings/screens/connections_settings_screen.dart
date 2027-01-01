import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/screens/settings/widgets/widgets.dart';
import 'package:two_eight_two/support/legal_urls.dart';

class ConnectionsSettingsScreen extends StatelessWidget {
  static const String route = '${SettingsScreen.route}/connections';
  const ConnectionsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final chevron = Icon(Icons.chevron_right, color: context.colors.textMuted);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connections'),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: ListView(
          children: [
            const SizedBox(height: 20),
            const StravaConnectionSection(),
            const SizedBox(height: 24),
            Text('Legal', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Terms of Service'),
                    leading: Icon(PhosphorIconsRegular.fileText, color: context.colors.accent),
                    trailing: chevron,
                    onTap: openTermsUrl,
                  ),
                  const Divider(indent: 15, endIndent: 15),
                  ListTile(
                    title: const Text('Privacy Policy'),
                    leading: Icon(PhosphorIconsRegular.shield, color: context.colors.accent),
                    trailing: chevron,
                    onTap: openPrivacyPolicyUrl,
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
