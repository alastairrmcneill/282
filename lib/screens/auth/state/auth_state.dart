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

class AuthState extends ChangeNotifier {
  final AuthRepository _authRepo;
  final UserState _userState;
  final AppFlagsRepository _appFlagsRepository;
  final FcmTokenRepository _fcmTokenRepo;
  final StravaConnectionsRepository _stravaConnectionsRepository;
  final Analytics _analytics;
  final Logger _logger;

  AuthState(
    this._authRepo,
    this._userState,
    this._appFlagsRepository,
    this._fcmTokenRepo,
    this._stravaConnectionsRepository,
    this._analytics,
    this._logger,
  );

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  StreamSubscription<String?>? _authSub;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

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
    String? source,
    String? gateSource,
  }) async {
    try {
      final user = _userState.currentUser;
      final packageInfo = await PackageInfo.fromPlatform();
      final platform = Platform.isIOS ? 'iOS' : 'Android';

      if (isNewUser) {
        await _analytics.setProfilePropertiesOnce({
          r'$created': DateTime.now().toUtc().toIso8601String(),
          'signup_method': method,
          'signup_platform': platform,
          'signup_onboarding_version': onboardingVersion,
          'signup_source': ?source,
          'signup_gate_source': ?gateSource,
        });
      }

      await _analytics.setProfileProperties({
        'platform': platform,
        'app_version': packageInfo.version,
        'sign_in_method': method,
        'munros_logged': user?.munrosCompleted ?? 0,
        if (user?.profileVisibility != null) 'profile_visibility': user!.profileVisibility,
      });
    } catch (e, st) {
      _logger.error('Failed to sync analytics profile: $e', stackTrace: st);
    }
  }

  Future<AuthResult> registerWithEmail({
    required RegistrationData registrationData,
    String? source,
    String? gateSource,
  }) async {
    _setLoading();

    try {
      final cred = await _authRepo.registerWithEmail(
        email: registrationData.email!,
        password: registrationData.password!,
        displayName: registrationData.displayName,
      );

      final firebaseUser = cred.user;
      if (firebaseUser == null) {
        throw Exception("User not returned from Firebase.");
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final isIOS = Platform.isIOS;

      final appUser = AppUser(
        uid: firebaseUser.uid,
        displayName: firebaseUser.displayName ?? registrationData.displayName ?? "New User",
        searchName: (firebaseUser.displayName ?? registrationData.displayName ?? "new user").toLowerCase(),
        firstName: registrationData.firstName,
        lastName: registrationData.lastName,
        signInMethod: "email",
        platform: isIOS ? "iOS" : "Android",
        appVersion: packageInfo.version,
        dateCreated: DateTime.now(),
        profileVisibility: Privacy.public,
      );

      await _userState.createUser(appUser: appUser);

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      _analytics.track(
        AnalyticsEvent.signUp,
        props: {
          AnalyticsProp.method: 'email',
          AnalyticsProp.platform: isIOS ? 'iOS' : 'Android',
          AnalyticsProp.source: ?source,
          AnalyticsProp.gateSource: ?gateSource,
        },
      );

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
    String? source,
    String? gateSource,
  }) async {
    _setLoading();

    try {
      final stravaToken = await _guestStravaToken();
      await _authRepo.signInWithEmail(email: email, password: password);
      final stravaReleased = await _releaseGuestStrava(stravaToken);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _analytics.identify(currentUserId!);
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(method: 'email', isNewUser: false);
      }

      _analytics.track(
        AnalyticsEvent.signIn,
        props: {
          AnalyticsProp.method: 'email',
          AnalyticsProp.source: ?source,
          AnalyticsProp.gateSource: ?gateSource,
        },
      );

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

  Future<AuthResult> signInWithApple({String? source, String? gateSource}) async {
    _setLoading();
    try {
      final result = await _authRepo.getAppleCredential();
      final (:cred, upgradedGuest: wasAnnonymous, :stravaReleased) = await _signInOrUpgrade(result.credential);
      final isNewUser = cred.additionalUserInfo?.isNewUser ?? false;
      final firebaseUser = cred.user;

      if (firebaseUser == null) {
        throw Exception("User not returned from Apple sign-in.");
      }

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      String displayName = "${result.givenName ?? ""} ${result.familyName ?? ""}".trim();
      String firstName = result.givenName ?? "";
      String lastName = result.familyName ?? "";

      // build names based on rules from your old code
      if (displayName.isEmpty) {
        final names = displayName.split(" ");
        if (names.length > 1) {
          firstName = names[0];
          lastName = names.sublist(1).join(" ");
        } else if (names.length == 1) {
          firstName = names[0];
        }
      }

      if (displayName.isEmpty) {
        displayName = "Apple User";
        firstName = "Apple";
        lastName = "User";
      }

      final packageInfo = await PackageInfo.fromPlatform();
      final isIOS = Platform.isIOS;

      final appUser = AppUser(
        uid: firebaseUser.uid,
        displayName: displayName,
        searchName: displayName.toLowerCase(),
        firstName: firstName,
        lastName: lastName,
        platform: isIOS ? "iOS" : "Android",
        appVersion: packageInfo.version,
        dateCreated: DateTime.now(),
        signInMethod: "apple sign in",
        profileVisibility: Privacy.public,
      );

      await _userState.createUser(appUser: appUser);

      if (isNewUser || wasAnnonymous) {
        _analytics.track(
          AnalyticsEvent.signUp,
          props: {
            AnalyticsProp.method: 'apple',
            AnalyticsProp.platform: isIOS ? 'iOS' : 'Android',
            AnalyticsProp.source: ?source,
            AnalyticsProp.gateSource: ?gateSource,
          },
        );
      } else {
        _analytics.track(
          AnalyticsEvent.signIn,
          props: {
            AnalyticsProp.method: 'apple',
            AnalyticsProp.source: ?source,
            AnalyticsProp.gateSource: ?gateSource,
          },
        );
      }

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(
          method: 'apple',
          isNewUser: isNewUser || wasAnnonymous,
          source: source,
          gateSource: gateSource,
        );
      }

      // An existing account has been onboarded already, even if this device doesn't know it.
      if (!isNewUser && !wasAnnonymous && currentUserId != null) {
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
      if (e.code == AuthorizationErrorCode.canceled) {
        // The user dismissed the Apple sign-in sheet — expected, not an error.
        _status = AuthStatus.initial;
        notifyListeners();
        return AuthResult(success: false, canceled: true);
      }

      _logger.error(e.toString(), stackTrace: st);
      _setError(e.message);
      return AuthResult(
        success: false,
        errorMessage: e.message,
      );
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithGoogle({String? source, String? gateSource}) async {
    _setLoading();
    try {
      final result = await _authRepo.getGoogleCredential();
      final (:cred, upgradedGuest: wasAnnonymous, :stravaReleased) = await _signInOrUpgrade(result.credential);
      final isNewUser = cred.additionalUserInfo?.isNewUser ?? false;
      final firebaseUser = cred.user;
      if (firebaseUser == null) {
        throw Exception("User not returned from Google sign-in.");
      }

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      final google = firebaseUser.providerData.where((p) => p.providerId == 'google.com').firstOrNull;
      final googleDisplayName = firebaseUser.displayName ?? google?.displayName ?? "";
      final names = googleDisplayName.split(" ");
      String firstName = "";
      String lastName = "";
      if (names.length > 1) {
        firstName = names[0];
        lastName = names.sublist(1).join(" ");
      } else if (names.length == 1) {
        firstName = names[0];
      }

      final isIOS = Platform.isIOS;
      final packageInfo = await PackageInfo.fromPlatform();

      final appUser = AppUser(
        uid: firebaseUser.uid,
        displayName: googleDisplayName,
        firstName: firstName,
        lastName: lastName,
        searchName: googleDisplayName.toLowerCase(),
        profilePictureURL: firebaseUser.photoURL ?? result.photoUrl,
        platform: isIOS ? "iOS" : "Android",
        appVersion: packageInfo.version,
        dateCreated: DateTime.now(),
        signInMethod: "google sign in",
        profileVisibility: Privacy.public,
      );

      await _userState.createUser(appUser: appUser);

      if (isNewUser) {
        _analytics.track(
          AnalyticsEvent.signUp,
          props: {
            AnalyticsProp.method: 'google',
            AnalyticsProp.platform: isIOS ? 'iOS' : 'Android',
            AnalyticsProp.source: ?source,
            AnalyticsProp.gateSource: ?gateSource,
          },
        );
      } else {
        _analytics.track(
          AnalyticsEvent.signIn,
          props: {
            AnalyticsProp.method: 'google',
            AnalyticsProp.source: ?source,
            AnalyticsProp.gateSource: ?gateSource,
          },
        );
      }

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await _syncAnalyticsProfile(
          method: 'google',
          isNewUser: isNewUser || wasAnnonymous,
          source: source,
          gateSource: gateSource,
        );
      }

      // An existing account has been onboarded already, even if this device doesn't know it.
      if (!isNewUser && !wasAnnonymous && currentUserId != null) {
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
    } on GoogleSignInException catch (e, st) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // The user dismissed the Google sign-in sheet — expected, not an error.
        _status = AuthStatus.initial;
        notifyListeners();
        return AuthResult(success: false, canceled: true);
      }

      _logger.error("Google Sign In Error: $e", stackTrace: st);
      _setError("There was an error signing in with Google.");
      return AuthResult(
        success: false,
        errorMessage: "There was an error signing in with Google.",
      );
    } catch (e, st) {
      _logAuthError(e, st);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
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
      final packageInfo = await PackageInfo.fromPlatform();
      final isIOS = Platform.isIOS;

      final appUser = AppUser(
        uid: user.uid,
        displayName: "Guest",
        searchName: "guest",
        firstName: "Guest",
        lastName: "Guest",
        platform: isIOS ? "iOS" : "Android",
        appVersion: packageInfo.version,
        dateCreated: DateTime.now(),
        signInMethod: "anonymous",
        profileVisibility: Privacy.public,
      );

      await _userState.createUser(appUser: appUser);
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

  Future<AuthResult> deleteUser(AppUser appUser) async {
    _setLoading();
    try {
      await _analytics.track(AnalyticsEvent.deleteAccount);

      await _userState.deleteUser(appUser: appUser);
      if (_userState.status == UserStatus.error) throw Exception(_userState.error.message);
      await _authRepo.deleteAuthUser();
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
