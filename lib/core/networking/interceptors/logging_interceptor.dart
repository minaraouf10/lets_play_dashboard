import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Verbose request/response logging in debug builds only — release builds get
/// a no-op so nothing sensitive reaches production logs.
Interceptor buildLoggingInterceptor() {
  if (!kDebugMode) return _SilentInterceptor();

  return PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseHeader: false,
    responseBody: true,
    error: true,
    compact: true,
    maxWidth: 120,
  );
}

class _SilentInterceptor extends Interceptor {}
