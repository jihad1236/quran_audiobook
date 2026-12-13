import 'package:equatable/equatable.dart';

/// User's saved Surah-library state: favourites and recently opened.
class LibraryPrefsEntity extends Equatable {
  const LibraryPrefsEntity({required this.favorites, required this.recents});

  /// What a fresh install shows.
  static const defaults = LibraryPrefsEntity(
    favorites: {1, 18, 36, 55, 67, 112},
    recents: [1, 55, 18],
  );

  final Set<int> favorites;
  final List<int> recents;

  @override
  List<Object?> get props => [favorites, recents];
}
