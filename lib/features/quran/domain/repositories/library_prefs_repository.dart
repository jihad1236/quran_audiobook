import '../entities/library_prefs_entity.dart';

/// Persisted Surah-library preferences. Reads are synchronous so the library
/// bloc can start with saved data and no loading flash.
abstract interface class LibraryPrefsRepository {
  LibraryPrefsEntity load();
  Future<void> saveFavorites(Set<int> ids);
  Future<void> saveRecents(List<int> ids);
}
