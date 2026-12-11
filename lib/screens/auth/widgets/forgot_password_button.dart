import 'package:provider/provider.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';

class ForgotPasswordButton extends StatelessWidget {
  const ForgotPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        context.read<AppHaptics>().success();
        Navigator.of(context).pushNamed(ForgotPasswordScreen.route);
      },
      child: const Text('Forgot your password?'),
    );
  }
}
