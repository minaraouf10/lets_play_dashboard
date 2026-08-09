part of 'auth_cubit.dart';

/// Session status the router redirects on.
enum AuthStatus {
  /// Still resolving the persisted session on cold start.
  unknown,
  authenticated,
  unauthenticated,
}

/// Session state, kept separate from any one form's state.
class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.failure,
    this.isSubmitting = false,
  });

  final AuthStatus status;
  final AppUser? user;
  final Failure? failure;

  /// True while a sign-in, registration or reset request is in flight.
  final bool isSubmitting;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    Failure? failure,
    bool? isSubmitting,
    bool clearFailure = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      failure: clearFailure ? null : (failure ?? this.failure),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, user, failure, isSubmitting];
}
