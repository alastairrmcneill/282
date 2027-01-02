import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:two_eight_two/analytics/analytics.dart';
import 'package:two_eight_two/config/onboarding_config.dart';
import 'package:two_eight_two/helpers/device_info_helper.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/screens/notifiers.dart';

typedef _SocialProfile = ({String displayName, String firstName, String lastName, String? photoUrl});

class AuthState extends ChangeNotifier {
  final AuthRepository _authRepo;
  final UserState _userState;
  final AppFlagsRepository _appFlagsRepository;
  final FcmTokenRepository _fcmTokenRepo;
  final StravaConnectionsRepository _stravaConnectionsRepository;
  final StorageRepository _storageRepo;
  final Analytics _analytics;
  final Logger _logger;

  AuthState(
    this._authRepo,
    this._userState,
    this._appFlagsRepository,
    this._fcmTokenRepo,
    this._stravaConnectionsRepository,
    this._storageRepo,
    this._analytics,
    this._logger,
  );

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  StreamSubscription<String?>? _authSub;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

  String get _platform => Platform.isIOS ? 'iOS' : 'Android';

  String? get currentUserId => _authRepo.currentUserId;
  bool get isAnonymous => _authRepo.firebaseUser?.isAnonymous ?? true;

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _errorMessage = message;
    notifyListeners();
  }

  void _setAuthenticated() {
    _status = AuthStatus.authenticated;
    _errorMessage = null;
    notifyListeners();
  }

  // Firebase auth codes that represent an expected, user-caused condition
  // (wrong password, needs to sign in again before a sensitive action, etc.)
  // rather than an app bug. These are still surfaced to the user via
  // _setError — they just aren't reported to Sentry as production errors.
  static const _expectedAuthErrorCodes = {
    'invalid-credential',
    'wrong-password',
    'user-not-found',
    'user-mismatch',
    'requires-recent-login',
    'too-many-requests',
    'email-already-in-use',
    'credential-already-in-use',
    'account-exists-with-different-credential',
    'weak-password',
    'invalid-email',
  };

  void _logAuthError(Object error, StackTrace stackTrace) {
    if (error is FirebaseAuthException && _expectedAuthErrorCodes.contains(error.code)) {
      _logger.info('Expected auth error: $error');
    } else {
      _logger.logPossibleNetworkError('Auth request failed', error, stackTrace: stackTrace);
    }
  }

  // Read while still signed in as the guest. Null when there is no Strava link to release.
  Future<String?> _guestStravaToken() async {
    final guest = _authRepo.firebaseUser;
    if (guest == null || !guest.isAnonymous) return null;
    try {
      final connection = await _stravaConnectionsRepository.stravaConnectionForUser(userId: guest.uid);
      return connection == null ? null : await guest.getIdToken();
    } catch (e, st) {
      _logger.error('Failed to check guest Strava connection', error: e, stackTrace: st);
      return null;
    }
  }

  // Strava allows one 282 account per athlete, so a left-behind guest must let go of it.
  Future<bool> _releaseGuestStrava(String? token) async {
    if (token == null) return false;
    try {
      await _stravaConnectionsRepository.disconnect(token: token);
      return true;
    } catch (e, st) {
      _logger.error('Failed to release guest Strava connection', error: e, stackTrace: st);
      return false;
    }
  }

  /// Links the credential to a guest, or signs into the account that already owns it.
  Future<({UserCredential cred, bool upgradedGuest, bool stravaReleased})> _signInOrUpgrade(
    OAuthCredential credential,
  ) async {
    if (!(_authRepo.firebaseUser?.isAnonymous ?? false)) {
      final cred = await _authRepo.signInWithCredential(credential);
      return (cred: cred, upgradedGuest: false, stravaReleased: false);
    }

    final stravaToken = await _guestStravaToken();
    try {
      final cred = await _authRepo.linkWithCredential(credential);
      return (cred: cred, upgradedGuest: true, stravaReleased: false);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
      // Apple credentials are single use, so prefer the fresh one Firebase hands back.
      final cred = await _authRepo.signInWithCredential(e.credential ?? credential);
      return (cred: cred, upgradedGuest: false, stravaReleased: await _releaseGuestStrava(stravaToken));
    }
  }

  /// Removes the anonymous account made for Strava when onboarding ends without signing up.
  Future<void> discardGuest() async {
    final guest = _authRepo.firebaseUser;
    if (guest == null || !guest.isAnonymous) return;
    try {
      await _releaseGuestStrava(await _guestStravaToken());
      await _userState.userRepository.deleteUserWithUID(uid: guest.uid);
      await _authRepo.deleteAuthUser();
    } catch (e, st) {
      _logger.error('Failed to delete guest account', error: e, stackTrace: st);
      await _authRepo.signOut();
    }
    _userState.reset();
    _status = AuthStatus.initial;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _authSub = null;
    super.dispose();
  }

  Future<void> _syncAnalyticsProfile({
    required String method,
    required bool isNewUser,
    required String source,
    String? gateSource,
  }) async {
    try {
      final user = _userState.currentUser;
      final packageInfo = await PackageInfo.fromPlatform();

      if (isNewUser) {
        await _analytics.setProfilePropertiesOnce({
          r'$created': DateTime.now().toUtc().toIso8601String(),
          'signup_method': method,
          'signup_platform': _platform,
          'signup_onboarding_version': onboardingVersion,
          'signup_source': source,
          'signup_gate_source': ?gateSource,
        });
      }

      await _analytics.setProfileProperties({
        'platform': _platform,
        'app_version': packageInfo.version,
        'sign_in_method': method,
        'munros_logged': user?.munrosCompleted ?? 0,
        if (user?.profileVisibility != null) 'profile_visibility': user!.profileVisibility,
      });
    } catch (e, st) {
      _logger.error('Failed to sync analytics profile: $e', stackTrace: st);
    }
  }

  Future<AppUser> _newAppUser({
    required String uid,
    required String displayName,
    required String signInMethod,
    String? firstName,
    String? lastName,
    String? profilePictureURL,
  }) async {
    final packageInfo = await PackageInfo.fromPlatform();

    if (profilePictureURL == null || profilePictureURL == '') {
      profilePictureURL = _generateRandomProfilePictureURL();
    }
    return AppUser(
      uid: uid,
      displayName: displayName,
      searchName: displayName.toLowerCase(),
      firstName: firstName,
      lastName: lastName,
      profilePictureURL: profilePictureURL,
      signInMethod: signInMethod,
      platform: _platform,
      appVersion: packageInfo.version,
      dateCreated: DateTime.now(),
      profileVisibility: Privacy.public,
    );
  }

  // Onboarding sign-ins have no gate and happen before onboarding is marked complete.
  String _authSource(String? gateSource) => gateSource == null && !_appFlagsRepository.onboardingCompleted
      ? AnalyticsSource.firstRunOnboarding
      : AnalyticsSource.inAppOnboarding;

  void _trackAuth(String event, String method, {required String source, String? gateSource}) {
    _analytics.track(
      event,
      props: {
        AnalyticsProp.method: method,
        if (event == AnalyticsEvent.signUp) AnalyticsProp.platform: _platform,
        AnalyticsProp.source: source,
        AnalyticsProp.gateSource: ?gateSource,
      },
    );
  }

  Future<AuthResult> registerWithEmail({
    required RegistrationData registrationData,
    String? gateSource,
  }) async {
    _setLoading();

    try {
      final source = _authSource(gateSource);
      final cred = await _authRepo.registerWithEmail(
        email: registrationData.email!,
        password: registrationData.password!,
        displayName: registrationData.displayName,
      );

      final firebaseUser = cred.user;
      if (firebaseUser == null) {
        throw Exception("User not returned from Firebase.");
      }

      final displayName = firebaseUser.displayName ?? registrationData.displayName ?? "New User";
      await _userState.createUser(
        appUser: await _newAppUser(
          uid: firebaseUser.uid,
          displayName: displayName,
          firstName: registrationData.firstName,
          lastName: registrationData.lastName,
          signInMethod: "email",
        ),
      );

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      _trackAuth(AnalyticsEvent.signUp, 'email', source: source, gateSource: gateSource);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(
          method: 'email',
          isNewUser: true,
          source: source,
          gateSource: gateSource,
        );
      }

      // State doesn’t navigate – just tell UI what to do.
      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(success: true, showOnboarding: showOnboarding, userId: currentUserId);
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    String? gateSource,
  }) async {
    _setLoading();

    try {
      final source = _authSource(gateSource);
      final stravaToken = await _guestStravaToken();
      await _authRepo.signInWithEmail(email: email, password: password);
      final stravaReleased = await _releaseGuestStrava(stravaToken);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _analytics.identify(currentUserId!);
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(method: 'email', isNewUser: false, source: source);
      }

      _trackAuth(AnalyticsEvent.signIn, 'email', source: source, gateSource: gateSource);

      // An existing account has been onboarded already, even if this device doesn't know it.
      if (currentUserId != null) await _appFlagsRepository.setShowInAppOnboarding(currentUserId!, false);

      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(
        success: true,
        showOnboarding: showOnboarding,
        userId: currentUserId,
        stravaReleased: stravaReleased,
      );
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithApple({String? gateSource}) {
    return _signInWithProvider(
      method: 'apple',
      gateSource: gateSource,
      getCredential: () async {
        final apple = await _authRepo.getAppleCredential();
        final name = "${apple.givenName ?? ""} ${apple.familyName ?? ""}".trim();
        // Apple only sends the name the first time.
        final profile = name.isEmpty
            ? (displayName: "Apple User", firstName: "Apple", lastName: "User", photoUrl: null)
            : (displayName: name, firstName: apple.givenName ?? "", lastName: apple.familyName ?? "", photoUrl: null);
        return (credential: apple.credential, profile: (User _) => profile);
      },
    );
  }

  Future<AuthResult> signInWithGoogle({String? gateSource}) {
    return _signInWithProvider(
      method: 'google',
      gateSource: gateSource,
      getCredential: () async {
        final google = await _authRepo.getGoogleCredential();
        return (
          credential: google.credential,
          profile: (User user) {
            final provider = user.providerData.where((p) => p.providerId == 'google.com').firstOrNull;
            final name = user.displayName ?? provider?.displayName ?? "";
            final names = name.split(" ");
            return (
              displayName: name,
              firstName: names.first,
              lastName: names.skip(1).join(" "),
              photoUrl: user.photoURL ?? google.photoUrl,
            );
          },
        );
      },
    );
  }

  Future<AuthResult> _signInWithProvider({
    required String method,
    required Future<({OAuthCredential credential, _SocialProfile Function(User) profile})> Function() getCredential,
    String? gateSource,
  }) async {
    _setLoading();
    try {
      final source = _authSource(gateSource);
      final (:credential, :profile) = await getCredential();
      final (:cred, :upgradedGuest, :stravaReleased) = await _signInOrUpgrade(credential);
      final isNewUser = (cred.additionalUserInfo?.isNewUser ?? false) || upgradedGuest;
      final firebaseUser = cred.user;
      if (firebaseUser == null) {
        throw Exception("User not returned from $method sign-in.");
      }

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      final details = profile(firebaseUser);
      await _userState.createUser(
        appUser: await _newAppUser(
          uid: firebaseUser.uid,
          displayName: details.displayName,
          firstName: details.firstName,
          lastName: details.lastName,
          profilePictureURL: details.photoUrl,
          signInMethod: "$method sign in",
        ),
      );

      _trackAuth(
        isNewUser ? AnalyticsEvent.signUp : AnalyticsEvent.signIn,
        method,
        source: source,
        gateSource: gateSource,
      );

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(method: method, isNewUser: isNewUser, source: source, gateSource: gateSource);
      }

      // An existing account has been onboarded already, even if this device doesn't know it.
      if (!isNewUser && currentUserId != null) {
        await _appFlagsRepository.setShowInAppOnboarding(currentUserId!, false);
      }

      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(
        success: true,
        showOnboarding: showOnboarding,
        userId: currentUserId,
        stravaReleased: stravaReleased,
      );
    } on SignInWithAppleAuthorizationException catch (e, st) {
      if (e.code == AuthorizationErrorCode.canceled) return _canceled();
      _logger.error(e.toString(), stackTrace: st);
      _setError(e.message);
      return AuthResult(success: false, errorMessage: e.message);
    } on GoogleSignInException catch (e, st) {
      if (e.code == GoogleSignInExceptionCode.canceled) return _canceled();
      _logger.error("Google Sign In Error: $e", stackTrace: st);
      const message = "There was an error signing in with Google.";
      _setError(message);
      return AuthResult(success: false, errorMessage: message);
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  // The user dismissed the sign-in sheet: expected, not an error.
  AuthResult _canceled() {
    _status = AuthStatus.initial;
    notifyListeners();
    return AuthResult(success: false, canceled: true);
  }

  Future<AuthResult> signInAnonymously({void Function(String uid)? onSignedIn}) async {
    _setLoading();
    try {
      final userCredential = await _authRepo.signInAnonymously(onSignedIn: onSignedIn);
      final user = userCredential.user;

      if (user == null) {
        _setError("Failed to sign in anonymously.");
        return AuthResult(success: false, errorMessage: "Failed to sign in anonymously.");
      }
      await _userState.createUser(
        appUser: await _newAppUser(
          uid: user.uid,
          displayName: "Guest",
          firstName: "Guest",
          lastName: "Guest",
          signInMethod: "anonymous",
        ),
      );
      _setAuthenticated();
      return AuthResult(success: true, userId: user.uid);
    } catch (e, st) {
      _logger.error(e.toString(), stackTrace: st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> forgotPassword({required String email}) async {
    _setLoading();
    try {
      await _authRepo.sendPasswordResetEmail(email);
      _status = AuthStatus.initial;
      notifyListeners();
      return AuthResult(success: true);
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signOut() async {
    _setLoading();
    try {
      await _analytics.track(AnalyticsEvent.signOut);

      // Deactivate FCM token for this device before signing out
      final user = _userState.currentUser;
      if (user != null && user.uid != null) {
        try {
          final deviceInfo = await DeviceInfoHelper.getDeviceInfo();
          await _fcmTokenRepo.deactivateToken(
            userId: user.uid!,
            deviceId: deviceInfo.deviceId,
          );
          await _analytics.reset();
        } catch (e, st) {
          // Log but don't fail sign-out if token deactivation fails
          _logger.error('Failed to deactivate FCM token', error: e, stackTrace: st);
        }
      }

      await _authRepo.signOut();
      _userState.reset();

      _status = AuthStatus.initial;
      notifyListeners();
      return AuthResult(success: true);
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  List<String> get _providerIds => _authRepo.firebaseUser?.providerData.map((p) => p.providerId).toList() ?? [];

  bool get needsPasswordToReauthenticate =>
      _providerIds.contains('password') && !_providerIds.any((id) => id == 'apple.com' || id == 'google.com');

  /// Signs the current user in again. Guests have no login to repeat, so they pass straight through.
  Future<AuthResult> reauthenticate({String? password}) async {
    try {
      if (needsPasswordToReauthenticate) {
        final email = _authRepo.firebaseUser!.email!;
        await _authRepo.reauthenticate(EmailAuthProvider.credential(email: email, password: password!));
      } else if (_providerIds.contains('apple.com')) {
        await _authRepo.reauthenticate((await _authRepo.getAppleCredential()).credential);
      } else if (_providerIds.contains('google.com')) {
        await _authRepo.reauthenticate((await _authRepo.getGoogleCredential()).credential);
      }
      return AuthResult(success: true);
    } catch (e, st) {
      final canceled =
          e is SignInWithAppleAuthorizationException && e.code == AuthorizationErrorCode.canceled ||
          e is GoogleSignInException && e.code == GoogleSignInExceptionCode.canceled;
      if (canceled) return AuthResult(success: false, canceled: true);
      _logAuthError(e, st);
      return AuthResult(success: false, errorMessage: "Couldn't confirm it's you. Please try again.");
    }
  }

  Future<AuthResult> deleteUser(AppUser appUser) async {
    _setLoading();
    try {
      await _analytics.track(AnalyticsEvent.deleteAccount);

      await _userState.deleteUser(appUser: appUser);
      if (_userState.status == UserStatus.error) throw Exception(_userState.error.message);
      try {
        await _authRepo.deleteAuthUser();
      } on FirebaseAuthException {
        // A guest can't sign in again, and its data is already gone.
        if (_authRepo.firebaseUser?.isAnonymous != true) rethrow;
        await _authRepo.signOut();
      }
      await _analytics.reset();
      _status = AuthStatus.initial;
      notifyListeners();
      return AuthResult(success: true);
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  String _generateRandomProfilePictureURL() {
    List<String> profilePictures = [
      'celtic-double-spiral.png',
      'celtic-eight-loop-braid.png',
      'celtic-five-loop-braid.png',
      'celtic-four-corners.png',
      'celtic-infinity-and-ring.png',
      'celtic-six-loop-braid.png',
      'celtic-swirl.png',
      'celtic-three-rings.png',
      'celtic-trinity-and-ring.png',
      'celtic-trinity-knot.png',
      'celtic-triple-spiral.png',
      'celtic-woven-rosette.png',
    ];

    int randomIndex = DateTime.now().millisecondsSinceEpoch % profilePictures.length;
    return _storageRepo.defaultProfilePictureURL(profilePictures[randomIndex]);
  }
}

enum AuthStatus { initial, loading, authenticated, error }

class AuthResult {
  final bool success;
  final String? userId;
  final bool showOnboarding;
  final bool canceled;
  final bool stravaReleased;
  final String? errorMessage;

  AuthResult({
    required this.success,
    this.userId,
    this.showOnboarding = false,
    this.canceled = false,
    this.stravaReleased = false,
    this.errorMessage,
  });
}
