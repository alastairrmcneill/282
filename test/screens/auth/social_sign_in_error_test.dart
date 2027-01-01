import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/screens/auth/auth_home_screen.dart';
import 'package:two_eight_two/screens/auth/screens/screens.dart';
import 'package:two_eight_two/screens/notifiers.dart';
import 'package:two_eight_two/support/app_haptics.dart';
import 'package:two_eight_two/support/theme.dart';

class _FakeAuthState extends ChangeNotifier implements AuthState {
  final AuthResult result;
  _FakeAuthState(this.result);

  @override
  AuthStatus get status => AuthStatus.initial;

  @override
  Future<AuthResult> signInWithApple({String? gateSource}) async => result;

  @override
  Future<AuthResult> signInWithGoogle({String? gateSource}) async => result;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHaptics implements AppHaptics {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeAnalytics implements Analytics {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  const errorText = "Couldn't sign in with Google. Please try again.";

  Future<void> tapSignIn(WidgetTester tester, Widget screen, String button, AuthResult result) async {
    // Height of a small phone; extra width allows for the wide test font
    await tester.binding.setSurfaceSize(const Size(500, 667));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>(create: (_) => _FakeAuthState(result)),
          Provider<Analytics>(create: (_) => _FakeAnalytics()),
          Provider<AppHaptics>(create: (_) => _FakeHaptics()),
        ],
        child: MaterialApp(theme: MyTheme.lightTheme, home: screen),
      ),
    );
    await tester.tap(find.text(button));
    await tester.pump();
  }

  final screens = <String, Widget Function()>{
    'AuthHomeScreen': () => const AuthHomeScreen(),
    'SignUpScreen': () => SignUpScreen(onSuccess: (_, _) async {}),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name shows an error when Google sign-in fails', (tester) async {
      await tapSignIn(tester, build(), 'Continue with Google', AuthResult(success: false));
      expect(find.text(errorText), findsOneWidget);
    });

    testWidgets('$name shows no error when Google sign-in is cancelled', (tester) async {
      await tapSignIn(tester, build(), 'Continue with Google', AuthResult(success: false, canceled: true));
      expect(find.text(errorText), findsNothing);
    });
  }
}
