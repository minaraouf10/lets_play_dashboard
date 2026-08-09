import 'package:firebase_auth/firebase_auth.dart';

import '../errors/exceptions.dart' as app;

/// Wraps [FirebaseAuth] and normalises its error codes into readable messages.
///
/// The authentication module's data source depends on this rather than on
/// Firebase directly, keeping the SDK swappable.
abstract class AuthService {
  User? get currentUser;

  Stream<User?> authStateChanges();

  Future<User> signInWithEmail({
    required String email,
    required String password,
  });

  Future<User> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> updateProfile({String? displayName, String? photoUrl});

  Future<void> signOut();

  Future<void> deleteAccount();
}

class FirebaseAuthServiceImpl implements AuthService {
  const FirebaseAuthServiceImpl(this._auth);

  final FirebaseAuth _auth;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _requireUser(credential);
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  @override
  Future<User> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final User user = _requireUser(credential);

      if (displayName != null && displayName.isNotEmpty) {
        await user.updateDisplayName(displayName);
        await user.reload();
        return _auth.currentUser ?? user;
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  @override
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const app.AuthException(
        message: 'You need to be signed in to update your profile.',
        code: 'no-current-user',
      );
    }
    try {
      if (displayName != null) await user.updateDisplayName(displayName);
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  @override
  Future<void> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const app.AuthException(
        message: 'You need to be signed in to delete your account.',
        code: 'no-current-user',
      );
    }
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw app.AuthException(message: _message(e), code: e.code);
    }
  }

  User _requireUser(UserCredential credential) {
    final User? user = credential.user;
    if (user == null) {
      throw const app.AuthException(
        message: 'Sign-in succeeded but no account was returned.',
        code: 'missing-user',
      );
    }
    return user;
  }

  /// Turns Firebase's terse codes into something a person can act on.
  String _message(FirebaseAuthException e) => switch (e.code) {
        'invalid-email' => 'That email address is not valid.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Incorrect email or password.',
        'email-already-in-use' => 'That email is already registered.',
        'weak-password' => 'Choose a password with at least 6 characters.',
        'operation-not-allowed' => 'Email sign-in is not enabled.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'requires-recent-login' => 'Please sign in again to continue.',
        'network-request-failed' =>
          'No internet connection. Please check your network.',
        _ => e.message ?? 'Authentication failed. Please try again.',
      };
}
