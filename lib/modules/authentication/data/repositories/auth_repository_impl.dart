import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Fulfils [AuthRepository] against Firebase, converting exceptions to
/// [Failure]s at the boundary.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Stream<AppUser?> authStateChanges() => _remote.authStateChanges();

  @override
  AppUser? get currentUser => _remote.currentUser;

  @override
  Future<Either<Failure, AppUser>> signIn({
    required String email,
    required String password,
  }) =>
      _guard(() => _remote.signIn(email: email, password: password));

  @override
  Future<Either<Failure, AppUser>> register({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _guard(
        () => _remote.register(
          email: email,
          password: password,
          displayName: displayName,
        ),
      );

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) =>
      _guard(() async {
        await _remote.sendPasswordReset(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> signOut() => _guard(() async {
        await _remote.signOut();
        return unit;
      });

  /// Runs [action], mapping any [AppException] to its matching [Failure].
  ///
  /// There is no connectivity precheck here: Firebase Auth surfaces its own
  /// `network-request-failed`, and blocking sign-out while offline would
  /// strand the user in a session they asked to leave.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right<Failure, T>(await action());
    } on AppException catch (e) {
      return Left<Failure, T>(mapExceptionToFailure(e));
    }
  }
}
