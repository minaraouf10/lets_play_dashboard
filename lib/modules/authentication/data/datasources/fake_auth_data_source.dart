import 'dart:async';

import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';
import 'auth_remote_data_source.dart';

/// In-memory stand-in for [AuthRemoteDataSource], used before Firebase is
/// provisioned.
///
/// Accepts **any** email and password: the point is to get past the login
/// screen, not to model a credential store. It is only ever registered when
/// [DevFlags.useFakeBackend] is set, which is impossible in a release build.
class FakeAuthDataSource implements AuthRemoteDataSource {
  FakeAuthDataSource();

  /// Broadcast so the repository and the router can both listen.
  final StreamController<AppUserModel?> _authState =
      StreamController<AppUserModel?>.broadcast();

  AppUserModel? _currentUser;

  /// Mirrors Firebase's own latency closely enough that loading spinners and
  /// disabled submit buttons actually get exercised.
  static const Duration _latency = Duration(milliseconds: 400);

  @override
  Stream<AppUserModel?> authStateChanges() async* {
    // Replay current state to each new listener, as Firebase does.
    yield _currentUser;
    yield* _authState.stream;
  }

  @override
  AppUserModel? get currentUser => _currentUser;

  @override
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    return _emit(_userFor(email));
  }

  @override
  Future<AppUserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await Future<void>.delayed(_latency);
    return _emit(_userFor(email, displayName: displayName));
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      Future<void>.delayed(_latency);

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(_latency);
    _currentUser = null;
    _authState.add(null);
  }

  AppUserModel _emit(AppUserModel user) {
    _currentUser = user;
    _authState.add(user);
    return user;
  }

  /// Builds a signed-in user from whatever was typed.
  ///
  /// The role is [UserRole.administrator] so the dashboard is reachable once
  /// the router starts enforcing `canViewDashboard`.
  AppUserModel _userFor(String email, {String? displayName}) {
    final String trimmed = email.trim();
    return AppUserModel(
      id: 'dev-user',
      email: trimmed.isEmpty ? 'dev@letsplay.test' : trimmed,
      displayName: displayName?.trim().isNotEmpty ?? false
          ? displayName!.trim()
          : 'Dev User',
      role: UserRole.administrator,
      isEmailVerified: true,
    );
  }
}
