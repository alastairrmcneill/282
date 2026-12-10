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
  final Analytics _analytics;
  final Logger _logger;

  AuthState(
    this._authRepo,
    this._userState,
    this._appFlagsRepository,
    this._fcmTokenRepo,
    this._analytics,
    this._logger,
  );

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  StreamSubscription<String?>? _authSub;

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

  String? get currentUserId => _authRepo.currentUserId;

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

  @override
  void dispose() {
    _authSub?.cancel();
    _authSub = null;
    super.dispose();
  }

  static String get _platform => Platform.isIOS ? 'iOS' : 'Android';

  /// Keeps the Mixpanel profile current. Called on every sign-in and on app open.
  Future<void> syncAnalyticsProfile({
    String? method,
    bool isNewUser = false,
    AnalyticsSource? source,
    String? gateSource,
  }) async {
    try {
      final user = _userState.currentUser;
      final packageInfo = await PackageInfo.fromPlatform();

      if (isNewUser) {
        await _analytics.setProfilePropertiesOnce({
          AnalyticsProp.created: DateTime.now(),
          AnalyticsProp.signupMethod: method,
          AnalyticsProp.signupPlatform: _platform,
          AnalyticsProp.signupOnboardingVersion: onboardingVersion,
          AnalyticsProp.signupSource: source,
          AnalyticsProp.signupGateSource: gateSource,
        });
      }

      await _analytics.setProfileProperties({
        AnalyticsProp.platform: _platform,
        AnalyticsProp.appVersion: packageInfo.version,
        AnalyticsProp.signInMethod: method,
        AnalyticsProp.profileVisibility: user?.profileVisibility,
      });
    } catch (e, st) {
      _logger.error('Failed to sync analytics profile: $e', stackTrace: st);
    }
  }

  void _trackAuthSuccess({
    required String method,
    required bool isNewUser,
    AnalyticsSource? source,
    String? gateSource,
  }) {
    _analytics.track(isNewUser ? AnalyticsEvent.signUp : AnalyticsEvent.signIn, props: {
      AnalyticsProp.method: method,
      if (isNewUser) AnalyticsProp.platform: _platform,
      AnalyticsProp.source: source,
      AnalyticsProp.gateSource: gateSource,
    });
  }

  void _trackAuthFailed({
    required String method,
    required Object error,
    AnalyticsSource? source,
    String? gateSource,
  }) {
    _analytics.track(AnalyticsEvent.authFailed, props: {
      AnalyticsProp.method: method,
      AnalyticsProp.reason: switch (error) {
        FirebaseAuthException e => e.code,
        SignInWithAppleAuthorizationException e => e.code.name,
        GoogleSignInException e => e.code.name,
        _ => 'unknown',
      },
      AnalyticsProp.source: source,
      AnalyticsProp.gateSource: gateSource,
    });
  }

  Future<AuthResult> registerWithEmail({
    required RegistrationData registrationData,
    AnalyticsSource? source,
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
        displayName: firebaseUser.displayName ?? "New User",
        searchName: (firebaseUser.displayName ?? "new user").toLowerCase(),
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

      _trackAuthSuccess(method: 'email', isNewUser: true, source: source, gateSource: gateSource);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await syncAnalyticsProfile(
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
      _trackAuthFailed(method: 'email', error: e, source: source, gateSource: gateSource);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    AnalyticsSource? source,
    String? gateSource,
  }) async {
    _setLoading();

    try {
      await _authRepo.signInWithEmail(email: email, password: password);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _analytics.identify(currentUserId!);
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await syncAnalyticsProfile(method: 'email');
      }

      _trackAuthSuccess(method: 'email', isNewUser: false, source: source, gateSource: gateSource);

      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(success: true, showOnboarding: showOnboarding, userId: currentUserId);
    } catch (e, st) {
      _logAuthError(e, st);
      _trackAuthFailed(method: 'email', error: e, source: source, gateSource: gateSource);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithApple({AnalyticsSource? source, String? gateSource}) async {
    _setLoading();
    try {
      final result = await _authRepo.signInWithApple();
      final cred = result.cred;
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

      _trackAuthSuccess(method: 'apple', isNewUser: isNewUser, source: source, gateSource: gateSource);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await syncAnalyticsProfile(
          method: 'apple',
          isNewUser: isNewUser,
          source: source,
          gateSource: gateSource,
        );
      }

      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(success: true, showOnboarding: showOnboarding, userId: currentUserId);
    } on SignInWithAppleAuthorizationException catch (e, st) {
      if (e.code == AuthorizationErrorCode.canceled) {
        // The user dismissed the Apple sign-in sheet — expected, not an error.
        _trackAuthFailed(method: 'apple', error: e, source: source, gateSource: gateSource);
        _status = AuthStatus.initial;
        notifyListeners();
        return AuthResult(success: false, canceled: true);
      }

      _logger.error(e.toString(), stackTrace: st);
      _trackAuthFailed(method: 'apple', error: e, source: source, gateSource: gateSource);
      _setError(e.message);
      return AuthResult(
        success: false,
        errorMessage: e.message,
      );
    } catch (e, st) {
      _logger.error(e.toString(), stackTrace: st);
      _trackAuthFailed(method: 'apple', error: e, source: source, gateSource: gateSource);
      _setError(e.toString());
      return AuthResult(success: false, errorMessage: e.toString());
    }
  }

  Future<AuthResult> signInWithGoogle({AnalyticsSource? source, String? gateSource}) async {
    _setLoading();
    try {
      final cred = await _authRepo.signInWithGoogle();
      final isNewUser = cred.additionalUserInfo?.isNewUser ?? false;
      final firebaseUser = cred.user;
      if (firebaseUser == null) {
        throw Exception("User not returned from Google sign-in.");
      }

      if (currentUserId != null) await _analytics.identify(currentUserId!);

      final googleDisplayName = firebaseUser.displayName ?? "";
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
        displayName: firebaseUser.displayName ?? "New User",
        firstName: firstName,
        lastName: lastName,
        searchName: (firebaseUser.displayName ?? "new user").toLowerCase(),
        profilePictureURL: firebaseUser.photoURL,
        platform: isIOS ? "iOS" : "Android",
        appVersion: packageInfo.version,
        dateCreated: DateTime.now(),
        signInMethod: "google sign in",
        profileVisibility: Privacy.public,
      );

      await _userState.createUser(appUser: appUser);

      _trackAuthSuccess(method: 'google', isNewUser: isNewUser, source: source, gateSource: gateSource);

      // Load essential user data after successful authentication
      if (currentUserId != null) {
        await _userState.readUser(uid: currentUserId);
        await _userState.loadBlockedUsers();
        await syncAnalyticsProfile(
          method: 'google',
          isNewUser: isNewUser,
          source: source,
          gateSource: gateSource,
        );
      }

      final showOnboarding = _appFlagsRepository.showInAppOnboarding(currentUserId ?? "");

      _setAuthenticated();
      return AuthResult(success: true, showOnboarding: showOnboarding, userId: currentUserId);
    } on GoogleSignInException catch (e, st) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // The user dismissed the Google sign-in sheet — expected, not an error.
        _trackAuthFailed(method: 'google', error: e, source: source, gateSource: gateSource);
        _status = AuthStatus.initial;
        notifyListeners();
        return AuthResult(success: false, canceled: true);
      }

      _logger.error("Google Sign In Error: $e", stackTrace: st);
      _trackAuthFailed(method: 'google', error: e, source: source, gateSource: gateSource);
      _setError("There was an error signing in with Google.");
      return AuthResult(
        success: false,
        errorMessage: "There was an error signing in with Google.",
      );
    } catch (e, st) {
      _logger.error(e.toString(), stackTrace: st);
      _trackAuthFailed(method: 'google', error: e, source: source, gateSource: gateSource);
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
        } catch (e, st) {
          // Log but don't fail sign-out if token deactivation fails
          _logger.error('Failed to deactivate FCM token', error: e, stackTrace: st);
        }
      }

      await _authRepo.signOut();
      await _analytics.reset();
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
  final String? errorMessage;

  AuthResult({
    required this.success,
    this.userId,
    this.showOnboarding = false,
    this.canceled = false,
    this.errorMessage,
  });
}
