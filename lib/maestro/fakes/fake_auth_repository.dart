import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:two_eight_two/maestro/backend/fake_account.dart';
import 'package:two_eight_two/maestro/backend/fake_backend.dart';
import 'package:two_eight_two/maestro/fakes/fake_firebase_user.dart';
import 'package:two_eight_two/maestro/fakes/fake_user_credential.dart';
import 'package:two_eight_two/repos/repos.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._backend);

  final FakeBackend _backend;
  final StreamController<String?> _authIdChanges = StreamController<String?>.broadcast();

  @override
  Stream<String?> get authIdChanges => _authIdChanges.stream;

  @override
  String? get currentUserId => _backend.currentUserId;

  @override
  User? get firebaseUser {
    final uid = _backend.currentUserId;
    if (uid == null) return null;
    return FakeFirebaseUser(uid: uid, displayName: _backend.displayNameOf(uid));
  }

  @override
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _backend.run('auth.registerWithEmail', () {
      final normalisedEmail = email.trim().toLowerCase();
      if (_backend.accounts.containsKey(normalisedEmail)) {
        throw FirebaseAuthException(code: 'email-already-in-use', message: 'Email already in use.');
      }
      final uid = _backend.newId('user');
      _backend.accounts[normalisedEmail] = FakeAccount(uid: uid, email: normalisedEmail, password: password);
      _setCurrentUser(uid);
      return FakeUserCredential(FakeFirebaseUser(uid: uid, email: normalisedEmail, displayName: displayName));
    });
  }

  @override
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _backend.run('auth.signInWithEmail', () {
      final account = _backend.accounts[email.trim().toLowerCase()];
      if (account == null || account.password != password) {
        throw FirebaseAuthException(code: 'invalid-credential', message: 'Invalid credentials.');
      }
      _setCurrentUser(account.uid);
      return FakeUserCredential(
        FakeFirebaseUser(uid: account.uid, email: account.email, displayName: _backend.displayNameOf(account.uid)),
      );
    });
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _backend.run('auth.sendPasswordResetEmail', () {
      if (!_backend.accounts.containsKey(email.trim().toLowerCase())) {
        throw FirebaseAuthException(code: 'user-not-found', message: 'No user with that email.');
      }
    });
  }

  @override
  Future<void> signOut() => _backend.run('auth.signOut', () => _setCurrentUser(null));

  @override
  Future<void> deleteAuthUser() {
    return _backend.run('auth.deleteAuthUser', () {
      _backend.accounts.removeWhere((_, account) => account.uid == _backend.currentUserId);
      _setCurrentUser(null);
    });
  }

  @override
  Future<({UserCredential cred, String? givenName, String? familyName})> signInWithApple() {
    return _backend.run('auth.signInWithApple', () => throw _socialSignInUnavailable());
  }

  @override
  Future<UserCredential> signInWithGoogle() {
    return _backend.run('auth.signInWithGoogle', () => throw _socialSignInUnavailable());
  }

  FirebaseAuthException _socialSignInUnavailable() =>
      FirebaseAuthException(code: 'operation-not-allowed', message: 'Social sign-in is not available in the harness.');

  void _setCurrentUser(String? uid) {
    _backend.currentUserId = uid;
    _authIdChanges.add(uid);
  }
}
