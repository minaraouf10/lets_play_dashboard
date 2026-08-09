import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

/// Talks to Firebase Auth for credentials and to Firestore for the profile
/// document that carries the user's role.
abstract class AuthRemoteDataSource {
  Stream<AppUserModel?> authStateChanges();

  AppUserModel? get currentUser;

  Future<AppUserModel> signIn({
    required String email,
    required String password,
  });

  Future<AppUserModel> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({
    required AuthService authService,
    required FirestoreService firestore,
  })  : _auth = authService,
        _firestore = firestore;

  final AuthService _auth;
  final FirestoreService _firestore;

  @override
  Stream<AppUserModel?> authStateChanges() => _auth.authStateChanges().map(
        (fb.User? user) =>
            user == null ? null : AppUserModel.fromFirebaseUser(user),
      );

  @override
  AppUserModel? get currentUser {
    final fb.User? user = _auth.currentUser;
    return user == null ? null : AppUserModel.fromFirebaseUser(user);
  }

  @override
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final fb.User user =
        await _auth.signInWithEmail(email: email, password: password);
    return _withProfileRole(user);
  }

  @override
  Future<AppUserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final fb.User user = await _auth.registerWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );

    final AppUserModel model = AppUserModel.fromFirebaseUser(user);
    // Seed the profile document so the role is queryable from day one.
    await _firestore.setDocument(
      collection: FirestorePaths.users,
      documentId: model.id,
      data: model.toJson(),
    );
    return model;
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email);

  @override
  Future<void> signOut() => _auth.signOut();

  /// Reads the role from the profile document, defaulting to learner when the
  /// document is missing rather than failing the sign-in.
  Future<AppUserModel> _withProfileRole(fb.User user) async {
    try {
      final Map<String, dynamic> profile = await _firestore.getDocument(
        collection: FirestorePaths.users,
        documentId: user.uid,
      );
      return AppUserModel.fromFirebaseUser(
        user,
        role: AppUserModel.fromJson(profile).role,
      );
    } on NotFoundException {
      return AppUserModel.fromFirebaseUser(user, role: UserRole.learner);
    }
  }
}
