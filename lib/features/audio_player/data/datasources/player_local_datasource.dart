import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/player_preferences_model.dart';

abstract interface class PlayerLocalDataSource {
  PlayerPreferencesModel read();
  Future<void> write(PlayerPreferencesModel model);
}

class PlayerLocalDataSourceImpl implements PlayerLocalDataSource {
  const PlayerLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  PlayerPreferencesModel read() {
    final raw = _storage.getString(StorageKeys.player);
    if (raw == null) return const PlayerPreferencesModel();
    try {
      return PlayerPreferencesModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const PlayerPreferencesModel();
    }
  }

  @override
  Future<void> write(PlayerPreferencesModel model) =>
      _storage.setString(StorageKeys.player, jsonEncode(model.toJson()));
}
