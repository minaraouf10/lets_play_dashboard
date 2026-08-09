import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

part 'settings_state.dart';

/// Holds user preferences and writes each change straight through.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
  })  : _getSettings = getSettings,
        _saveSettings = saveSettings,
        super(const SettingsState());

  final GetSettings _getSettings;
  final SaveSettings _saveSettings;

  Future<void> load() async {
    final Either<Failure, AppSettings> result =
        await _getSettings(const NoParams());
    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) => state.copyWith(failure: failure),
        (AppSettings settings) =>
            state.copyWith(settings: settings, clearFailure: true),
      ),
    );
  }

  Future<void> setThemeMode(AppThemeMode mode) =>
      _save(state.settings.copyWith(themeMode: mode));

  Future<void> setLocale(AppLocale locale) =>
      _save(state.settings.copyWith(locale: locale));

  Future<void> setSoundEnabled(bool enabled) =>
      _save(state.settings.copyWith(soundEnabled: enabled));

  Future<void> setNotificationsEnabled(bool enabled) =>
      _save(state.settings.copyWith(notificationsEnabled: enabled));

  /// Applies [settings] optimistically, then reverts if the write fails.
  Future<void> _save(AppSettings settings) async {
    final AppSettings previous = state.settings;
    emit(state.copyWith(settings: settings, clearFailure: true));

    final Either<Failure, AppSettings> result = await _saveSettings(settings);
    if (isClosed) return;

    result.fold(
      (Failure failure) =>
          emit(state.copyWith(settings: previous, failure: failure)),
      (_) {},
    );
  }
}
