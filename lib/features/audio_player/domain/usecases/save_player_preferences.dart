import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/player_preferences.dart';
import '../repositories/player_preferences_repository.dart';

class SavePlayerPreferences implements UseCase<Unit, PlayerPreferences> {
  const SavePlayerPreferences(this._repository);

  final PlayerPreferencesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(PlayerPreferences params) async {
    try {
      await _repository.save(params);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure());
    }
  }
}
