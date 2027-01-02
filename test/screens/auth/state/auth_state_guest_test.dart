import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

class _User extends Fake implements User {
  _User(this.uid, {required this.isAnonymous});

  @override
  final String uid;
  @override
  final bool isAnonymous;
  @override
  String? get displayName => 'Jane Doe';
  @override
  String? get photoURL => null;
  @override
  List<UserInfo> get providerData => [];
  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token-$uid';
}

class _Credential extends Fake implements UserCredential {
  _Credential(this.user);

  @override
  final User user;
  @override
  AdditionalUserInfo? get additionalUserInfo => null;
}

class _AuthRepository extends Fake implements AuthRepository {
  _User current = _User('guest', isAnonymous: true);
  bool signInFails = false;

  @override
  User? get firebaseUser => current;
  @override
  String? get currentUserId => current.uid;

  @override
  Future<({OAuthCredential credential, String? photoUrl})> getGoogleCredential() async =>
      (credential: GoogleAuthProvider.credential(idToken: 'id'), photoUrl: null);

  @override
  Future<UserCredential> linkWithCredential(OAuthCredential credential) async =>
      throw FirebaseAuthException(code: 'credential-already-in-use');

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    if (signInFails) throw FirebaseAuthException(code: 'user-disabled');
    current = _User('existing', isAnonymous: false);
    return _Credential(current);
  }
}

class _Strava extends Fake implements StravaConnectionsRepository {
  final released = <String?>[];

  @override
  Future<StravaConnection?> stravaConnectionForUser({required String userId}) async => _Connection();
  @override
  Future<void> disconnect({String? token}) async => released.add(token);
}

class _Connection extends Fake implements StravaConnection {}

class _UserState extends Fake implements UserState {
  @override
  AppUser? get currentUser => null;
  @override
  Future<void> createUser({required AppUser appUser}) async {}
  @override
  Future<void> readUser({String? uid}) async {}
  @override
  Future<void> loadBlockedUsers() async {}
}

class _AppFlags extends Fake implements AppFlagsRepository {
  @override
  bool onboardingCompleted = false;
  @override
  @override
  bool showInAppOnboarding(String userId) => false;
  @override
  Future<void> setShowInAppOnboarding(String userId, bool v) async {}
}

class _FcmTokens extends Fake implements FcmTokenRepository {}

class _Analytics extends Fake implements Analytics {
  @override
  Future<void> identify(String userId) async {}
  final sources = <Object?>[];
  @override
  Future<void> track(String event, {Map<String, Object?>? props}) async => sources.add(props?[AnalyticsProp.source]);
  @override
  Future<void> setProfileProperties(Map<String, Object?> props) async {}
  @override
  Future<void> setProfilePropertiesOnce(Map<String, Object?> props) async {}
}

class _Logger extends Fake implements Logger {
  @override
  void info(String message, {Map<String, Object?>? context}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Map<String, Object?>? context}) {}
}

class _Storage extends Fake implements StorageRepository {
  @override
  String defaultProfilePictureURL(String fileName) => fileName;
}

void main() {
  late _AuthRepository auth;
  late _Strava strava;
  late _AppFlags flags;
  late _Analytics analytics;
  late AuthState state;

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: '282',
      packageName: 'p',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    );
    auth = _AuthRepository();
    strava = _Strava();
    flags = _AppFlags();
    analytics = _Analytics();
    state = AuthState(
      auth,
      _UserState(),
      flags,
      _FcmTokens(),
      strava,
      _Storage(),
      analytics,
      _Logger(),
    );
  });

  test('a guest with an existing account is signed into it and releases Strava as the guest', () async {
    final result = await state.signInWithGoogle();

    expect(result.userId, 'existing');
    expect(result.stravaReleased, isTrue);
    expect(strava.released, ['token-guest']);
  });

  test('a guest keeps their Strava connection when the existing account cannot be signed into', () async {
    auth.signInFails = true;

    final result = await state.signInWithGoogle();

    expect(result.success, isFalse);
    expect(strava.released, isEmpty);
  });

  test('sign-ins are tagged with the flow they came from', () async {
    await state.signInWithGoogle();
    auth.current = _User('guest', isAnonymous: true);
    await state.signInWithGoogle(gateSource: 'follow_button');
    auth.current = _User('guest', isAnonymous: true);
    flags.onboardingCompleted = true;
    await state.signInWithGoogle();

    expect(analytics.sources, [
      AnalyticsSource.firstRunOnboarding,
      AnalyticsSource.inAppOnboarding,
      AnalyticsSource.inAppOnboarding,
    ]);
  });
}
