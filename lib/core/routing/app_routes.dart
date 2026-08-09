/// Every route path and name in one place, so navigation calls never carry
/// raw string literals.
abstract final class AppRoutes {
  // Authentication
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // Learning — the impact dashboard lives here.
  static const String dashboard = '/dashboard';
  static const String lessonDetail = '/dashboard/lesson/:lessonId';

  // Games
  static const String games = '/games';
  static const String gameDetail = '/games/:gameId';

  // Profile
  static const String profile = '/profile';

  // Settings
  static const String settings = '/settings';

  /// Builds a concrete lesson path from its id.
  static String lessonDetailPath(String lessonId) =>
      '/dashboard/lesson/$lessonId';

  /// Builds a concrete game path from its id.
  static String gameDetailPath(String gameId) => '/games/$gameId';
}

/// Named-route identifiers used with `context.goNamed` / `pushNamed`.
abstract final class RouteNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String register = 'register';
  static const String forgotPassword = 'forgotPassword';
  static const String dashboard = 'dashboard';
  static const String lessonDetail = 'lessonDetail';
  static const String games = 'games';
  static const String gameDetail = 'gameDetail';
  static const String profile = 'profile';
  static const String settings = 'settings';
}
