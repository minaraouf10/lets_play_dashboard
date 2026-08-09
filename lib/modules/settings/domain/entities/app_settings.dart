import 'package:equatable/equatable.dart';

/// Which theme the user has chosen.
enum AppThemeMode { system, light, dark }

/// UI language. The app ships Arabic-first content with an English shell.
enum AppLocale {
  english('en', 'English'),
  arabic('ar', 'العربية');

  const AppLocale(this.code, this.label);

  final String code;
  final String label;
}

/// User preferences, persisted locally.
class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.locale = AppLocale.english,
    this.soundEnabled = true,
    this.notificationsEnabled = true,
  });

  final AppThemeMode themeMode;
  final AppLocale locale;

  /// Game and lesson audio. Central because the learning content is audio-led.
  final bool soundEnabled;

  final bool notificationsEnabled;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppLocale? locale,
    bool? soundEnabled,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[themeMode, locale, soundEnabled, notificationsEnabled];
}
