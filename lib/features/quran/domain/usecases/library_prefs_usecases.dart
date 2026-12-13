import '../entities/library_prefs_entity.dart';
import '../repositories/library_prefs_repository.dart';

class LoadLibraryPrefs {
  const LoadLibraryPrefs(this._repository);
  final LibraryPrefsRepository _repository;

  LibraryPrefsEntity call() => _repository.load();
}

class SaveFavoriteSurahs {
  const SaveFavoriteSurahs(this._repository);
  final LibraryPrefsRepository _repository;

  Future<void> call(Set<int> ids) => _repository.saveFavorites(ids);
}

class SaveRecentSurahs {
  const SaveRecentSurahs(this._repository);
  final LibraryPrefsRepository _repository;

  Future<void> call(List<int> ids) => _repository.saveRecents(ids);
}
