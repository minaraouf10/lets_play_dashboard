import 'package:get_it/get_it.dart';

import '../../../modules/settings/data/datasources/settings_local_data_source.dart';
import '../../../modules/settings/data/repositories/settings_repository_impl.dart';
import '../../../modules/settings/domain/repositories/settings_repository.dart';
import '../../../modules/settings/domain/usecases/settings_usecases.dart';
import '../../../modules/settings/presentation/cubit/settings_cubit.dart';
import '../../services/storage_service.dart';

/// Registers the settings module.
///
/// [SettingsCubit] is a lazy singleton because the root widget rebuilds the
/// whole app on theme and locale changes.
void registerSettingsModule(GetIt sl) {
  sl
    // Data sources
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl<StorageService>()),
    )

    // Repository
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
    )

    // Use cases
    ..registerLazySingleton<GetSettings>(
      () => GetSettings(sl<SettingsRepository>()),
    )
    ..registerLazySingleton<SaveSettings>(
      () => SaveSettings(sl<SettingsRepository>()),
    )

    // Presentation
    ..registerLazySingleton<SettingsCubit>(
      () => SettingsCubit(
        getSettings: sl<GetSettings>(),
        saveSettings: sl<SaveSettings>(),
      ),
    );
}
