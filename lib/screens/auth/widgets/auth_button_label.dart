import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/extensions/extensions.dart';

// Matches SignInWithAppleButton, which derives its font size from its height.
const double _fontSize = 48 * 0.43;

class AuthButtonLabel extends StatelessWidget {
  final Widget icon;
  final String label;

  const AuthButtonLabel({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon,
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: context.colors.authButtonText,
                  fontSize: _fontSize,
                  fontWeight: FontWeight.w400,
                  letterSpacing: -0.41,
                  height: 1,
                ),
          ),
        ),
      ],
    );
  }
}
