import 'package:dio/dio.dart';

import '../../errors/exceptions.dart' as app;

/// Converts Dio's transport-level errors into the app's own [app.AppException]
/// family, so repositories never pattern-match on [DioExceptionType].
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final app.AppException mapped = _map(err);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: mapped,
        message: mapped.message,
      ),
    );
  }

  app.AppException _map(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const app.TimeoutException();

      case DioExceptionType.connectionError:
        return const app.NetworkException();

      case DioExceptionType.cancel:
        return const app.ServerException(
          message: 'The request was cancelled.',
          code: 'cancelled',
        );

      case DioExceptionType.badCertificate:
        return const app.ServerException(
          message: 'The server certificate could not be verified.',
          code: 'bad-certificate',
        );

      case DioExceptionType.badResponse:
        return _mapStatus(err.response);

      case DioExceptionType.unknown:
        return app.ServerException(
          message: err.message ?? 'An unexpected network error occurred.',
          code: 'unknown',
        );
    }
  }

  app.AppException _mapStatus(Response<dynamic>? response) {
    final int? status = response?.statusCode;
    final String message = _extractMessage(response) ?? _defaultMessage(status);

    return switch (status) {
      401 || 403 => app.AuthException(message: message, code: 'unauthorized'),
      404 => app.NotFoundException(message: message),
      422 => app.ParsingException(message: message),
      _ => app.ServerException(
          message: message,
          code: status?.toString(),
          statusCode: status,
        ),
    };
  }

  /// Pulls a human-readable message out of the common error envelope shapes.
  String? _extractMessage(Response<dynamic>? response) {
    final dynamic data = response?.data;
    if (data is Map<String, dynamic>) {
      for (final String key in const <String>['message', 'error', 'detail']) {
        final dynamic value = data[key];
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return null;
  }

  String _defaultMessage(int? status) => switch (status) {
        400 => 'The request was invalid.',
        401 => 'Your session has expired. Please sign in again.',
        403 => "You don't have permission to do that.",
        404 => 'The requested resource was not found.',
        409 => 'That change conflicts with existing data.',
        429 => 'Too many requests. Please slow down.',
        final int code when code >= 500 =>
          'The server is having trouble. Please try again shortly.',
        _ => 'Something went wrong. Please try again.',
      };
}
