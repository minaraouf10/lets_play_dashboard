import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Loads the persisted preferences, falling back to defaults.
class GetSettings extends UseCase<AppSettings, NoParams> {
  const GetSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, AppSettings>> call(NoParams params) =>
      _repository.getSettings();
}

/// Persists updated preferences.
class SaveSettings extends UseCase<AppSettings, AppSettings> {
  const SaveSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, AppSettings>> call(AppSettings settings) =>
      _repository.saveSettings(settings);
}
