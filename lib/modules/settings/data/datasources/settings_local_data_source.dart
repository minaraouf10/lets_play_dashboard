import '../../../../core/services/storage_service.dart';
import '../models/app_settings_model.dart';

/// Persists preferences on the device.
abstract class SettingsLocalDataSource {
  /// Returns the stored settings, or defaults when nothing is saved yet.
  Future<AppSettingsModel> read();

  Future<void> write(AppSettingsModel settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._storage);

  final StorageService _storage;

  static const String _key = 'app_settings';

  @override
  Future<AppSettingsModel> read() async {
    final Map<String, dynamic>? json = _storage.getJson(_key);
    // Absent settings are not an error — first run just gets the defaults.
    return json == null
        ? const AppSettingsModel()
        : AppSettingsModel.fromJson(json);
  }

  @override
  Future<void> write(AppSettingsModel settings) =>
      _storage.setJson(_key, settings.toJson());
}
