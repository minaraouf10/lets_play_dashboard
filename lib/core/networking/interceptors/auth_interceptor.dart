import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../../services/token_provider.dart';

/// Attaches the current Firebase ID token to every outgoing request and, on a
/// 401, forces one token refresh before replaying the request exactly once.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenProvider tokenProvider,
    required Dio retryClient,
  })  : _tokenProvider = tokenProvider,
        _retryClient = retryClient;

  final TokenProvider _tokenProvider;

  /// A bare Dio without this interceptor, so a replayed request can't loop.
  final Dio _retryClient;

  static const String _retriedFlag = 'auth_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await _tokenProvider.currentToken();
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.authorizationHeader] =
          '${ApiConstants.bearerPrefix} $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;
    final bool alreadyRetried = request.extra[_retriedFlag] == true;

    if (err.response?.statusCode != 401 || alreadyRetried) {
      return handler.next(err);
    }

    final String? refreshed = await _tokenProvider.refreshToken();
    if (refreshed == null || refreshed.isEmpty) {
      await _tokenProvider.onAuthenticationLost();
      return handler.next(err);
    }

    request
      ..extra[_retriedFlag] = true
      ..headers[ApiConstants.authorizationHeader] =
          '${ApiConstants.bearerPrefix} $refreshed';

    try {
      final Response<dynamic> response = await _retryClient.fetch<dynamic>(
        request,
      );
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
