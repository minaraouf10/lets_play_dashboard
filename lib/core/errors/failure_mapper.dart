import 'package:dartz/dartz.dart';

import '../networking/network_info.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Translates an infrastructure [AppException] into its domain [Failure].
///
/// Lives in core because every repository needs exactly this mapping; keeping
/// one copy means a new exception type is handled everywhere at once.
Failure mapExceptionToFailure(AppException e) => switch (e) {
      NetworkException() => const NetworkFailure(),
      TimeoutException() => const TimeoutFailure(),
      AuthException() => AuthFailure(message: e.message, code: e.code),
      NotFoundException() => NotFoundFailure(message: e.message),
      ParsingException() => ParsingFailure(message: e.message),
      CacheException() => CacheFailure(message: e.message),
      ServerException() => ServerFailure(
          message: e.message,
          code: e.code,
          statusCode: e.statusCode,
        ),
      _ => UnknownFailure(message: e.message),
    };

/// Mixin for repositories that call a remote source and need the standard
/// "check connectivity → run → map exceptions" wrapper.
///
/// Repositories with a cache fallback (like the dashboard) implement their own
/// policy instead — this covers the common online-only case.
mixin RemoteRepositoryGuard {
  NetworkInfo get networkInfo;

  /// Runs [action] when online, converting any [AppException] to a [Failure].
  Future<Either<Failure, T>> guard<T>(Future<T> Function() action) async {
    if (!await networkInfo.isConnected) {
      return const Left<Failure, Never>(NetworkFailure());
    }
    try {
      return Right<Failure, T>(await action());
    } on AppException catch (e) {
      return Left<Failure, T>(mapExceptionToFailure(e));
    }
  }

  /// Same as [guard] but without the connectivity precheck, for operations
  /// that must run even when the checker reports no connection.
  Future<Either<Failure, T>> guardOffline<T>(
    Future<T> Function() action,
  ) async {
    try {
      return Right<Failure, T>(await action());
    } on AppException catch (e) {
      return Left<Failure, T>(mapExceptionToFailure(e));
    }
  }
}
