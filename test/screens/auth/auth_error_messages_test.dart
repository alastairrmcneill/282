import 'package:flutter_test/flutter_test.dart';
import 'package:two_eight_two/screens/auth/auth_error_messages.dart';

void main() {
  test('names the provider that is already linked', () {
    expect(
      mapAuthErrorMessage('[firebase_auth/credential-already-in-use] x', provider: 'Google'),
      'That Google account is already linked to another 282 account.',
    );
  });

  test('tells a provider user to use their original method', () {
    expect(
      mapAuthErrorMessage('[firebase_auth/account-exists-with-different-credential] x', provider: 'Apple'),
      contains('not with Apple'),
    );
  });

  test('falls back when there is no error detail', () {
    expect(mapAuthErrorMessage(null), 'Something went wrong. Please try again.');
  });
}
