import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/brick_card.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';

/// User preferences: theme, language, sound and notifications.
///
/// [SettingsCubit] is app-scoped (the root widget rebuilds on theme changes),
/// so this page reads it from context.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Settings', style: AppTypography.sectionTitle),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          final SettingsCubit cubit = context.read<SettingsCubit>();
          final AppSettings settings = state.settings;

          return ListView(
            padding: const EdgeInsets.all(AppDimens.gridGap),
            children: <Widget>[
              BrickCard(
                studColor: AppColors.cobalt,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text('Appearance',
                        style: AppTypography.sectionTitle),
                    const SizedBox(height: 12),
                    RadioGroup<AppThemeMode>(
                      groupValue: settings.themeMode,
                      onChanged: (AppThemeMode? next) {
                        if (next != null) cubit.setThemeMode(next);
                      },
                      child: Column(
                        children: <Widget>[
                          for (final AppThemeMode mode in AppThemeMode.values)
                            RadioListTile<AppThemeMode>(
                              value: mode,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                _themeLabel(mode),
                                style: AppTypography.stageName,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.gridGap),
              BrickCard(
                studColor: AppColors.tangerine,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text('Language', style: AppTypography.sectionTitle),
                    const SizedBox(height: 12),
                    RadioGroup<AppLocale>(
                      groupValue: settings.locale,
                      onChanged: (AppLocale? next) {
                        if (next != null) cubit.setLocale(next);
                      },
                      child: Column(
                        children: <Widget>[
                          for (final AppLocale locale in AppLocale.values)
                            RadioListTile<AppLocale>(
                              value: locale,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                locale.label,
                                style: AppTypography.stageName,
                                textDirection: locale == AppLocale.arabic
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimens.gridGap),
              BrickCard(
                studColor: AppColors.green,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text('Preferences',
                        style: AppTypography.sectionTitle),
                    const SizedBox(height: 4),
                    SwitchListTile(
                      value: settings.soundEnabled,
                      onChanged: cubit.setSoundEnabled,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Lesson & game sound',
                        style: AppTypography.stageName,
                      ),
                    ),
                    SwitchListTile(
                      value: settings.notificationsEnabled,
                      onChanged: cubit.setNotificationsEnabled,
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Practice reminders',
                        style: AppTypography.stageName,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _themeLabel(AppThemeMode mode) => switch (mode) {
        AppThemeMode.system => 'Match system',
        AppThemeMode.light => 'Light',
        AppThemeMode.dark => 'Dark',
      };
}
