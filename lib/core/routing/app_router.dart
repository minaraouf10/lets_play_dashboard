import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../modules/authentication/presentation/cubit/auth_cubit.dart';
import '../../modules/authentication/presentation/pages/forgot_password_page.dart';
import '../../modules/authentication/presentation/pages/login_page.dart';
import '../../modules/authentication/presentation/pages/register_page.dart';
import '../../modules/authentication/presentation/pages/splash_page.dart';
import '../../modules/games/presentation/pages/games_page.dart';
import '../../modules/learning/presentation/pages/dashboard_page.dart';
import '../../modules/profile/presentation/pages/profile_page.dart';
import '../../modules/settings/presentation/pages/settings_page.dart';
import '../widgets/app_state_views.dart';
import 'app_routes.dart';
import 'route_refresh_listenable.dart';

/// Builds the app's [GoRouter].
///
/// The router owns the auth gate: it re-evaluates its redirect whenever
/// [AuthCubit] emits, so signing in or out moves the user without any screen
/// having to call `go()` itself.
GoRouter createRouter({required AuthCubit authCubit}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: StreamRefreshListenable(authCubit.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final AuthStatus status = authCubit.state.status;
      final String location = state.matchedLocation;

      const Set<String> authRoutes = <String>{
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
      };
      final bool isOnAuthRoute = authRoutes.contains(location);
      final bool isOnSplash = location == AppRoutes.splash;

      // Hold on the splash screen until the persisted session resolves.
      if (status == AuthStatus.unknown) {
        return isOnSplash ? null : AppRoutes.splash;
      }

      if (status == AuthStatus.unauthenticated) {
        return isOnAuthRoute ? null : AppRoutes.login;
      }

      // Authenticated users have no business on splash or the auth screens.
      return (isOnSplash || isOnAuthRoute) ? AppRoutes.dashboard : null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: RouteNames.splash,
        builder: (BuildContext _, GoRouterState _) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: RouteNames.login,
        builder: (BuildContext _, GoRouterState _) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: RouteNames.register,
        builder: (BuildContext _, GoRouterState _) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (BuildContext _, GoRouterState _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: RouteNames.dashboard,
        builder: (BuildContext _, GoRouterState _) => const DashboardPage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'lesson/:lessonId',
            name: RouteNames.lessonDetail,
            builder: (BuildContext context, GoRouterState state) =>
                FeaturePlaceholderScreen(
              title: 'Lesson ${state.pathParameters['lessonId']}',
              description:
                  'Per-lesson drill-down is not built yet. The route, its '
                  'parameter and the module layout are in place.',
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.games,
        name: RouteNames.games,
        builder: (BuildContext _, GoRouterState _) => const GamesPage(),
        routes: <RouteBase>[
          GoRoute(
            path: ':gameId',
            name: RouteNames.gameDetail,
            builder: (BuildContext context, GoRouterState state) =>
                FeaturePlaceholderScreen(
              title: 'Game ${state.pathParameters['gameId']}',
              description:
                  'Gameplay is not built yet. The games module already has '
                  'its data, domain and presentation layers wired.',
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: RouteNames.profile,
        builder: (BuildContext _, GoRouterState _) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: RouteNames.settings,
        builder: (BuildContext _, GoRouterState _) => const SettingsPage(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        FeaturePlaceholderScreen(
      title: 'Page not found',
      description: 'No route matches ${state.uri}.',
    ),
  );
}
