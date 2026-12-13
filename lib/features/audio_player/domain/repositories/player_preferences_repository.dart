import '../entities/player_preferences.dart';

abstract interface class PlayerPreferencesRepository {
  /// Synchronous: preferences live in an already-loaded key/value store.
  PlayerPreferences load();
  Future<void> save(PlayerPreferences preferences);
}
