import '../../domain/entities/library_prefs_entity.dart';
import '../../domain/repositories/library_prefs_repository.dart';
import '../datasources/library_prefs_local_datasource.dart';

class LibraryPrefsRepositoryImpl implements LibraryPrefsRepository {
  const LibraryPrefsRepositoryImpl(this._local);

  final LibraryPrefsLocalDataSource _local;

  @override
  LibraryPrefsEntity load() => LibraryPrefsEntity(
    favorites: _local.favorites() ?? LibraryPrefsEntity.defaults.favorites,
    recents: _local.recents() ?? LibraryPrefsEntity.defaults.recents,
  );

  @override
  Future<void> saveFavorites(Set<int> ids) => _local.saveFavorites(ids);

  @override
  Future<void> saveRecents(List<int> ids) => _local.saveRecents(ids);
}
