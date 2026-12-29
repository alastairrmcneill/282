import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class OnboardingPrimaryButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final double height;

  const OnboardingPrimaryButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.height = 50,
  });
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: () {
          context.read<AppHaptics>().success();
          onPressed();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromRGBO(68, 186, 130, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              LucideIcons.chevron_right,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
