import '../../domain/entities/app_settings.dart';

/// JSON representation of [AppSettings] for local persistence.
class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    super.themeMode,
    super.locale,
    super.soundEnabled,
    super.notificationsEnabled,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      themeMode: _themeFromKey(json['themeMode'] as String?),
      locale: _localeFromCode(json['locale'] as String?),
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    );
  }

  factory AppSettingsModel.fromEntity(AppSettings entity) {
    return AppSettingsModel(
      themeMode: entity.themeMode,
      locale: entity.locale,
      soundEnabled: entity.soundEnabled,
      notificationsEnabled: entity.notificationsEnabled,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'locale': locale.code,
        'soundEnabled': soundEnabled,
        'notificationsEnabled': notificationsEnabled,
      };

  static AppThemeMode _themeFromKey(String? key) =>
      AppThemeMode.values.firstWhere(
        (AppThemeMode mode) => mode.name == key,
        orElse: () => AppThemeMode.system,
      );

  static AppLocale _localeFromCode(String? code) =>
      AppLocale.values.firstWhere(
        (AppLocale locale) => locale.code == code,
        orElse: () => AppLocale.english,
      );
}
