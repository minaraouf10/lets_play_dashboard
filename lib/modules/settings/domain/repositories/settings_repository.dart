import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/app_settings.dart';

/// Reads and writes user preferences.
abstract class SettingsRepository {
  Future<Either<Failure, AppSettings>> getSettings();

  Future<Either<Failure, AppSettings>> saveSettings(AppSettings settings);
}
