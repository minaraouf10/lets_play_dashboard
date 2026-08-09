import 'package:firebase_auth/firebase_auth.dart';

/// Supplies bearer tokens to the networking layer.
///
/// Kept as an interface so [AuthInterceptor] depends on an abstraction rather
/// than on Firebase — the Dependency Inversion half of SOLID.
abstract class TokenProvider {
  /// The current ID token, or `null` when nobody is signed in.
  Future<String?> currentToken();

  /// Forces a refresh and returns the new token, or `null` if it failed.
  Future<String?> refreshToken();

  /// Called when refreshing fails and the session must be abandoned.
  Future<void> onAuthenticationLost();
}

class FirebaseTokenProvider implements TokenProvider {
  const FirebaseTokenProvider(this._auth);

  final FirebaseAuth _auth;

  @override
  Future<String?> currentToken() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken();
    } on FirebaseAuthException {
      return null;
    }
  }

  @override
  Future<String?> refreshToken() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(true);
    } on FirebaseAuthException {
      return null;
    }
  }

  @override
  Future<void> onAuthenticationLost() => _auth.signOut();
}
