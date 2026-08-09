import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/dependency_injection/injection_container.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'modules/authentication/presentation/cubit/auth_cubit.dart';
import 'modules/settings/domain/entities/app_settings.dart';
import 'modules/settings/presentation/cubit/settings_cubit.dart';

/// The app root.
///
/// [AuthCubit] and [SettingsCubit] are provided here because they outlive any
/// single route: the router redirects on the first, and the theme rebuilds on
/// the second.
class LetsPlayApp extends StatefulWidget {
  const LetsPlayApp({super.key});

  @override
  State<LetsPlayApp> createState() => _LetsPlayAppState();
}

class _LetsPlayAppState extends State<LetsPlayApp> {
  late final AuthCubit _authCubit = sl<AuthCubit>();
  late final SettingsCubit _settingsCubit = sl<SettingsCubit>()..load();

  /// Built once: rebuilding a GoRouter throws away the navigation stack.
  late final GoRouter _router = createRouter(authCubit: _authCubit);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<SettingsCubit>.value(value: _settingsCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (SettingsState prev, SettingsState next) =>
            prev.settings.themeMode != next.settings.themeMode ||
            prev.settings.locale != next.settings.locale,
        builder: (BuildContext context, SettingsState state) {
          return MaterialApp.router(
            title: AppConstants.dashboardTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeMode(state.settings.themeMode),
            locale: Locale(state.settings.locale.code),
            supportedLocales: <Locale>[
              for (final AppLocale locale in AppLocale.values)
                Locale(locale.code),
            ],
            routerConfig: _router,
          );
        },
      ),
    );
  }

  ThemeMode _themeMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}
