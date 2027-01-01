/// [provider] is 'Apple' or 'Google' when the failure came from that button.
String mapAuthErrorMessage(String? rawError, {String? provider}) {
  final error = rawError ?? '';

  if (error.contains('credential-already-in-use')) {
    return 'That ${provider ?? 'sign-in'} account is already linked to another 282 account.';
  }
  if (error.contains('account-exists-with-different-credential') || error.contains('email-already-in-use')) {
    return provider == null
        ? 'An account with this email already exists. Log in instead, using Apple or Google if you signed up that way.'
        : 'An account with this email already exists. Sign in the way you first did, not with $provider.';
  }
  if (error.contains('invalid-credential') || error.contains('wrong-password') || error.contains('user-not-found')) {
    return provider == null
        ? 'Incorrect email or password. If you signed up with Apple or Google, use that instead.'
        : "Couldn't verify your $provider sign in. Please try again.";
  }
  if (error.contains('weak-password')) return 'Password is too weak. Please choose a stronger password.';
  if (error.contains('invalid-email')) return 'Please enter a valid email address.';
  if (error.contains('user-disabled')) return 'This account has been disabled. Please contact support.';
  if (error.contains('too-many-requests')) return 'Too many attempts. Please wait a few minutes and try again.';
  if (error.contains('network')) return 'No connection. Check your internet and try again.';

  return provider == null
      ? 'Something went wrong. Please try again.'
      : "Couldn't sign in with $provider. Please try again.";
}
