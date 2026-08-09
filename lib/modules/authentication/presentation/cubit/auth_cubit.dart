import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_state.dart';

/// Owns the session: watches auth state and runs the credential use cases.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository repository,
    required SignIn signIn,
    required Register register,
    required SendPasswordReset sendPasswordReset,
    required SignOut signOut,
  })  : _repository = repository,
        _signIn = signIn,
        _register = register,
        _sendPasswordReset = sendPasswordReset,
        _signOut = signOut,
        super(const AuthState()) {
    _watchAuthState();
  }

  final AuthRepository _repository;
  final SignIn _signIn;
  final Register _register;
  final SendPasswordReset _sendPasswordReset;
  final SignOut _signOut;

  StreamSubscription<AppUser?>? _authSubscription;

  void _watchAuthState() {
    _authSubscription = _repository.authStateChanges().listen(
      (AppUser? user) {
        if (isClosed) return;
        emit(
          user == null
              ? state.copyWith(
                  status: AuthStatus.unauthenticated,
                  clearUser: true,
                  isSubmitting: false,
                )
              : state.copyWith(
                  status: AuthStatus.authenticated,
                  user: user,
                  isSubmitting: false,
                  clearFailure: true,
                ),
        );
      },
    );
  }

  Future<void> signIn({required String email, required String password}) =>
      _submit(
        () => _signIn(SignInParams(email: email, password: password)),
      );

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _submit(
        () => _register(
          RegisterParams(
            email: email,
            password: password,
            displayName: displayName,
          ),
        ),
      );

  Future<void> sendPasswordReset(String email) async {
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    final Either<Failure, Unit> result = await _sendPasswordReset(email);
    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) =>
            state.copyWith(isSubmitting: false, failure: failure),
        (_) => state.copyWith(isSubmitting: false, clearFailure: true),
      ),
    );
  }

  Future<void> signOut() async {
    await _signOut(const NoParams());
    // The auth-state stream drives the resulting state change.
  }

  /// Clears the last error, e.g. when the user edits the form again.
  void clearError() => emit(state.copyWith(clearFailure: true));

  /// Shared submit path for sign-in and registration.
  ///
  /// On success the auth-state stream emits the user, so this only has to
  /// handle the failure branch.
  Future<void> _submit(
    Future<Either<Failure, AppUser>> Function() action,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFailure: true));
    final Either<Failure, AppUser> result = await action();
    if (isClosed) return;

    result.fold(
      (Failure failure) =>
          emit(state.copyWith(isSubmitting: false, failure: failure)),
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    return super.close();
  }
}
