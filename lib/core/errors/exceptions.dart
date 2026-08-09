/// Infrastructure-level exceptions thrown by data sources.
///
/// These never escape the data layer: repositories catch them and map them to
/// [Failure]s so the domain layer stays free of infrastructure concerns.
library;

abstract class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

class ServerException extends AppException {
  const ServerException({required super.message, super.code, this.statusCode});

  final int? statusCode;
}

class NetworkException extends AppException {
  const NetworkException({
    super.message = 'No internet connection.',
    super.code = 'network-unavailable',
  });
}

class TimeoutException extends AppException {
  const TimeoutException({
    super.message = 'The request timed out.',
    super.code = 'timeout',
  });
}

class AuthException extends AppException {
  const AuthException({required super.message, super.code});
}

class CacheException extends AppException {
  const CacheException({
    super.message = 'Local storage operation failed.',
    super.code = 'cache-error',
  });
}

class ParsingException extends AppException {
  const ParsingException({
    super.message = 'Malformed payload.',
    super.code = 'parsing-error',
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'Resource not found.',
    super.code = 'not-found',
  });
}
