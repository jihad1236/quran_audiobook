import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/app_settings_entity.dart';
import '../repositories/settings_repository.dart';

/// Synchronous on purpose (see [SettingsRepository.getSettings]).
class GetSettings {
  const GetSettings(this._repository);

  final SettingsRepository _repository;

  Either<Failure, AppSettingsEntity> call() => _repository.getSettings();
}
