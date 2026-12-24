import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

import 'auth_state_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<AuthRepository>(),
  MockSpec<UserState>(),
  MockSpec<AppFlagsRepository>(),
  MockSpec<FcmTokenRepository>(),
  MockSpec<Analytics>(),
  MockSpec<Logger>(),
  MockSpec<UserCredential>(),
  MockSpec<User>(),
])
void main() {
  late MockAuthRepository authRepository;
  late MockUserState userState;
  late MockAnalytics analytics;
  late AuthState authState;

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: '282',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    authRepository = MockAuthRepository();
    userState = MockUserState();
    analytics = MockAnalytics();
    authState = AuthState(
      authRepository,
      userState,
      MockAppFlagsRepository(),
      MockFcmTokenRepository(),
      analytics,
      MockLogger(),
    );
  });

  group('deleteUser', () {
    test('does not sign out separately when the auth user is deleted', () async {
      final result = await authState.deleteUser(AppUser(uid: 'uid'));

      expect(result.success, true);
      verify(authRepository.deleteAuthUser()).called(1);
      verifyNever(authRepository.signOut());
    });

    test('signs out when the auth user cannot be deleted', () async {
      when(authRepository.deleteAuthUser()).thenThrow(FirebaseAuthException(code: 'requires-recent-login'));

      final result = await authState.deleteUser(AppUser(uid: 'uid'));

      expect(result.success, true);
      expect(authState.status, AuthStatus.initial);
      verify(authRepository.signOut()).called(1);
      verify(analytics.reset()).called(1);
    });
  });

  test('signInWithEmail ensures the profile exists before reading it', () async {
    final credential = MockUserCredential();
    final user = MockUser();
    when(user.uid).thenReturn('uid');
    when(user.displayName).thenReturn('Jane Doe');
    when(credential.user).thenReturn(user);
    when(authRepository.currentUserId).thenReturn('uid');
    when(authRepository.signInWithEmail(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => credential);

    final result = await authState.signInWithEmail(email: 'a@b.c', password: 'password');

    expect(result.success, true);
    final created = verifyInOrder([
      userState.createUser(appUser: captureAnyNamed('appUser')),
      userState.readUser(uid: 'uid'),
    ]).captured.first.single as AppUser;
    expect(created.uid, 'uid');
    expect(created.displayName, 'Jane Doe');
  });
}
