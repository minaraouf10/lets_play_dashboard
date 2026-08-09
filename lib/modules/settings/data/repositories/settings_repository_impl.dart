import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../models/app_settings_model.dart';

/// Fulfils [SettingsRepository] against device storage.
///
/// Settings are local-only, so there is no connectivity precheck here.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  Future<Either<Failure, AppSettings>> getSettings() async {
    try {
      return Right<Failure, AppSettings>(await _local.read());
    } on AppException catch (e) {
      return Left<Failure, AppSettings>(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, AppSettings>> saveSettings(
    AppSettings settings,
  ) async {
    try {
      await _local.write(AppSettingsModel.fromEntity(settings));
      return Right<Failure, AppSettings>(settings);
    } on AppException catch (e) {
      return Left<Failure, AppSettings>(mapExceptionToFailure(e));
    }
  }
}
