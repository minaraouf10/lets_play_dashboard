import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/app_user.dart';

/// Authentication operations the domain layer needs, stated without naming
/// Firebase.
abstract class AuthRepository {
  /// Emits the signed-in user, or `null` after sign-out.
  Stream<AppUser?> authStateChanges();

  /// The currently signed-in user, if any.
  AppUser? get currentUser;

  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, AppUser>> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<Either<Failure, Unit>> sendPasswordReset(String email);

  Future<Either<Failure, Unit>> signOut();
}
