import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Signs a returning user in with email and password.
class SignIn extends UseCase<AppUser, SignInParams> {
  const SignIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AppUser>> call(SignInParams params) {
    // Validate before touching the network — cheaper and clearer errors.
    if (!_isValidEmail(params.email)) {
      return Future<Either<Failure, AppUser>>.value(
        const Left<Failure, AppUser>(
          ValidationFailure(message: 'Enter a valid email address.'),
        ),
      );
    }
    if (params.password.isEmpty) {
      return Future<Either<Failure, AppUser>>.value(
        const Left<Failure, AppUser>(
          ValidationFailure(message: 'Enter your password.'),
        ),
      );
    }
    return _repository.signIn(
      email: params.email,
      password: params.password,
    );
  }
}

/// Creates a new account.
class Register extends UseCase<AppUser, RegisterParams> {
  const Register(this._repository);

  final AuthRepository _repository;

  /// Firebase's own floor; stated here so the rule lives in the domain.
  static const int minPasswordLength = 6;

  @override
  Future<Either<Failure, AppUser>> call(RegisterParams params) {
    if (!_isValidEmail(params.email)) {
      return Future<Either<Failure, AppUser>>.value(
        const Left<Failure, AppUser>(
          ValidationFailure(message: 'Enter a valid email address.'),
        ),
      );
    }
    if (params.password.length < minPasswordLength) {
      return Future<Either<Failure, AppUser>>.value(
        const Left<Failure, AppUser>(
          ValidationFailure(
            message: 'Choose a password with at least '
                '$minPasswordLength characters.',
          ),
        ),
      );
    }
    return _repository.register(
      email: params.email,
      password: params.password,
      displayName: params.displayName,
    );
  }
}

/// Sends a password-reset email.
class SendPasswordReset extends UseCase<Unit, String> {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) {
    if (!_isValidEmail(email)) {
      return Future<Either<Failure, Unit>>.value(
        const Left<Failure, Unit>(
          ValidationFailure(message: 'Enter a valid email address.'),
        ),
      );
    }
    return _repository.sendPasswordReset(email);
  }
}

/// Ends the current session.
class SignOut extends UseCase<Unit, NoParams> {
  const SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.signOut();
}

/// Deliberately permissive: real validation is the identity provider's job,
/// this only catches obvious typos before a round trip.
bool _isValidEmail(String email) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

class SignInParams extends Equatable {
  const SignInParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => <Object?>[email, password];
}

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String email;
  final String password;
  final String displayName;

  @override
  List<Object?> get props => <Object?>[email, password, displayName];
}
