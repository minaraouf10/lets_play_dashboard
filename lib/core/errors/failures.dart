import 'package:equatable/equatable.dart';

/// Base type for every recoverable error surfaced to the domain layer.
///
/// Repositories translate low-level [Exception]s into [Failure]s so that the
/// domain and presentation layers never depend on Dio, Firebase, or any other
/// infrastructure detail.
abstract class Failure extends Equatable {
  const Failure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => <Object?>[message, code];

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

/// A remote data source (REST or Firebase) answered with an error.
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => <Object?>[...super.props, statusCode];
}

/// The device has no usable internet connection.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection. Please check your network.',
    super.code = 'network-unavailable',
  });
}

/// A request exceeded its allotted time budget.
class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.message = 'The request timed out. Please try again.',
    super.code = 'timeout',
  });
}

/// Authentication or authorization was rejected.
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

/// Reading from or writing to device storage failed.
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Could not read locally stored data.',
    super.code = 'cache-error',
  });
}

/// A payload could not be parsed into the expected shape.
class ParsingFailure extends Failure {
  const ParsingFailure({
    super.message = 'Received malformed data from the server.',
    super.code = 'parsing-error',
  });
}

/// Client-side validation rejected the input before any I/O took place.
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code = 'validation'});
}

/// Nothing matched the requested identifier.
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'The requested resource was not found.',
    super.code = 'not-found',
  });
}

/// Escape hatch for genuinely unexpected errors.
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'Something went wrong. Please try again.',
    super.code = 'unknown',
  });
}
