import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_settings_entity.dart';
import '../repositories/settings_repository.dart';

class SaveSettings implements UseCase<Unit, AppSettingsEntity> {
  const SaveSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AppSettingsEntity params) =>
      _repository.saveSettings(params);
}
