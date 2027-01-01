import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/extensions/extensions.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/screens/screens.dart';
import 'package:two_eight_two/widgets/widgets.dart';

/// Signs the user in again, then deletes the account.
class DeleteAccountBottomSheet extends StatefulWidget {
  final AppUser user;

  const DeleteAccountBottomSheet({super.key, required this.user});

  static Future<void> show(BuildContext context, {required AppUser user}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      builder: (_) => DeleteAccountBottomSheet(user: user),
    );
  }

  @override
  State<DeleteAccountBottomSheet> createState() => _DeleteAccountBottomSheetState();
}

class _DeleteAccountBottomSheetState extends State<DeleteAccountBottomSheet> {
  final _password = TextEditingController();
  bool _isDeleting = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final authState = context.read<AuthState>();
    final stravaState = context.read<StravaState>();
    final completionState = context.read<MunroCompletionState>();
    final savedListState = context.read<SavedListState>();
    final navigator = Navigator.of(context);

    setState(() {
      _isDeleting = true;
      _error = null;
    });

    final confirmed = await authState.reauthenticate(password: _password.text);
    if (!confirmed.success) return _stop(confirmed.errorMessage);

    // Revoke with Strava first, while the user can still authenticate.
    final stravaStatus = await stravaState.getStravaConnectionStatus(userId: widget.user.uid!);
    if (stravaStatus == StravaConnectionStatus.connected) await stravaState.disconnect();

    final result = await authState.deleteUser(widget.user);
    if (!result.success) return _stop("Couldn't delete your account. Please try again.");

    completionState.reset();
    savedListState.reset();
    navigator.pushNamedAndRemoveUntil(HomeScreen.route, (route) => false);
  }

  void _stop(String? error) {
    if (!mounted) return;
    setState(() {
      _isDeleting = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final needsPassword = context.read<AuthState>().needsPasswordToReauthenticate;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_isDeleting,
      child: AppBottomSheet(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 30),
        children: [
          const SizedBox(height: 8),
          Text('Delete account', style: textTheme.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Log in to confirm. Your account and all its data will be permanently deleted.',
            style: textTheme.bodyLarge?.copyWith(color: context.colors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (needsPassword) ...[
            AppTextFormField(
              controller: _password,
              labelText: 'Password',
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
            ),
            const SizedBox(height: 12),
          ],
          if (_error != null) ...[
            Text(
              _error!,
              style: textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
          CtaButton(
            onPressed: _delete,
            disabled: _isDeleting,
            child: _isDeleting
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Log in and delete'),
          ),
          TextButton(
            onPressed: _isDeleting ? null : () => Navigator.of(context).pop(),
            child: Text('Cancel', style: TextStyle(color: context.colors.textMuted)),
          ),
        ],
      ),
    );
  }
}
