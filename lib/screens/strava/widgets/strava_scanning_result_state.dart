import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/screens/strava/widgets/check_mark_widget.dart';

class StravaScanningResultState extends StatelessWidget {
  final bool isError;
  final String title;
  final String subtitle;

  const StravaScanningResultState({
    super.key,
    required this.isError,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          isError ? const CheckMarkWidget(color: Colors.red, icon: PhosphorIconsBold.x) : const CheckMarkWidget(),
          const SizedBox(height: 32),
          Text(title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.colors.textSubtitle),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
