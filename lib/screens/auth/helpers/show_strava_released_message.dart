import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/screens/auth/state/auth_state.dart';
import 'package:two_eight_two/widgets/widgets.dart';

void showStravaReleasedMessage(BuildContext context, AuthResult result) {
  if (!result.stravaReleased) return;
  showSnackBar(context, "You're in your existing account. Connect Strava again from Settings.");
}
