import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/local_storage.dart';

abstract interface class LibraryPrefsLocalDataSource {
  Set<int>? favorites();
  List<int>? recents();
  Future<void> saveFavorites(Set<int> ids);
  Future<void> saveRecents(List<int> ids);
}

class LibraryPrefsLocalDataSourceImpl implements LibraryPrefsLocalDataSource {
  const LibraryPrefsLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  List<int>? _read(String key) {
    final raw = _storage.getString(key);
    if (raw == null) return null;
    try {
      return (jsonDecode(raw) as List).cast<int>();
    } catch (_) {
      return null; // corrupt value: fall back to defaults
    }
  }

  @override
  Set<int>? favorites() => _read(StorageKeys.favoriteSurahs)?.toSet();

  @override
  List<int>? recents() => _read(StorageKeys.recentSurahs);

  @override
  Future<void> saveFavorites(Set<int> ids) => _storage.setString(
    StorageKeys.favoriteSurahs,
    jsonEncode(ids.toList()..sort()),
  );

  @override
  Future<void> saveRecents(List<int> ids) =>
      _storage.setString(StorageKeys.recentSurahs, jsonEncode(ids));
}
