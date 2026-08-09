/// REST endpoint configuration for the Dio client.
abstract final class ApiConstants {
  /// Overridable at build time: `--dart-define=API_BASE_URL=https://...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.letsplay.example.com/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String contentTypeHeader = 'Content-Type';
  static const String acceptHeader = 'Accept';
  static const String applicationJson = 'application/json';
  static const String bearerPrefix = 'Bearer';

  // Endpoints
  static const String dashboardSummary = '/dashboard/summary';
  static const String learningProgress = '/learning/progress';
  static const String assessments = '/learning/assessments';
  static const String games = '/games';
  static const String profile = '/profile';
}
