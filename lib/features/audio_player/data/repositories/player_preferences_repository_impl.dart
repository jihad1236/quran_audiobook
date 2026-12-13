import '../../domain/entities/player_preferences.dart';
import '../../domain/repositories/player_preferences_repository.dart';
import '../datasources/player_local_datasource.dart';
import '../models/player_preferences_model.dart';

class PlayerPreferencesRepositoryImpl implements PlayerPreferencesRepository {
  const PlayerPreferencesRepositoryImpl(this._local);

  final PlayerLocalDataSource _local;

  @override
  PlayerPreferences load() => _local.read();

  @override
  Future<void> save(PlayerPreferences preferences) =>
      _local.write(PlayerPreferencesModel.fromEntity(preferences));
}
