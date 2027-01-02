import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class _Info extends Fake implements UserInfo {
  @override
  String get providerId => 'google.com';
}

class _User extends Fake implements User {
  _User({this.isAnonymous = false});

  @override
  final bool isAnonymous;
  @override
  List<UserInfo> get providerData => isAnonymous ? [] : [_Info()];
}

class _AuthRepository extends Fake implements AuthRepository {
  _User user = _User();
  bool cancels = false;
  final calls = <String>[];

  @override
  User? get firebaseUser => user;

  @override
  Future<({OAuthCredential credential, String? photoUrl})> getGoogleCredential() async {
    if (cancels) throw const GoogleSignInException(code: GoogleSignInExceptionCode.canceled);
    return (credential: GoogleAuthProvider.credential(idToken: 'id'), photoUrl: null);
  }

  @override
  Future<void> reauthenticate(AuthCredential credential) async => calls.add('reauthenticate');
  @override
  Future<void> deleteAuthUser() async => throw FirebaseAuthException(code: 'requires-recent-login');
  @override
  Future<void> signOut() async => calls.add('signOut');
}

class _UserState extends Fake implements UserState {
  @override
  UserStatus get status => UserStatus.loaded;
  @override
  Future<void> deleteUser({required AppUser appUser}) async {}
}

class _Analytics extends Fake implements Analytics {
  @override
  Future<void> track(String event, {Map<String, Object?>? props}) async {}
  @override
  Future<void> reset() async {}
}

class _Logger extends Fake implements Logger {
  @override
  void info(String message, {Map<String, Object?>? context}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Map<String, Object?>? context}) {}
}

class _Flags extends Fake implements AppFlagsRepository {}

class _FcmTokens extends Fake implements FcmTokenRepository {}

class _Strava extends Fake implements StravaConnectionsRepository {}

class _Storage extends Fake implements StorageRepository {}

void main() {
  late _AuthRepository repo;
  late AuthState state;
  final appUser = AppUser(uid: 'u1');

  setUp(() {
    repo = _AuthRepository();
    state = AuthState(repo, _UserState(), _Flags(), _FcmTokens(), _Strava(), _Storage(), _Analytics(), _Logger());
  });

  test('confirms identity with the provider the user signed in with', () async {
    final result = await state.reauthenticate();

    expect(result.success, isTrue);
    expect(repo.calls, ['reauthenticate']);
  });

  test('dismissing the sign-in sheet is a cancel', () async {
    repo.cancels = true;

    final result = await state.reauthenticate();

    expect(result.canceled, isTrue);
    expect(repo.calls, isEmpty);
  });

  test('a guest whose login cannot be removed is signed out', () async {
    repo.user = _User(isAnonymous: true);

    final result = await state.deleteUser(appUser);

    expect(result.success, isTrue);
    expect(repo.calls, ['signOut']);
  });

  test('a real account reports the failure', () async {
    final result = await state.deleteUser(appUser);

    expect(result.success, isFalse);
  });
}
