import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_settings_entity.dart';

abstract interface class SettingsRepository {
  /// Synchronous read so the first frame already has the saved settings.
  Either<Failure, AppSettingsEntity> getSettings();

  Future<Either<Failure, Unit>> saveSettings(AppSettingsEntity settings);
}
