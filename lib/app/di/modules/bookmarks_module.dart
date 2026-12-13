import 'package:get_it/get_it.dart';

import '../../../features/bookmarks/data/datasources/bookmarks_local_datasource.dart';
import '../../../features/bookmarks/data/repositories/bookmarks_repository_impl.dart';
import '../../../features/bookmarks/domain/repositories/bookmarks_repository.dart';
import '../../../features/bookmarks/domain/usecases/get_bookmarks.dart';
import '../../../features/bookmarks/domain/usecases/remove_bookmark.dart';
import '../../../features/bookmarks/domain/usecases/save_bookmarks.dart';
import '../../../features/bookmarks/domain/usecases/toggle_bookmark.dart';
import '../../../features/bookmarks/domain/usecases/update_bookmark_note.dart';
import '../../../features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';

void registerBookmarksModule(GetIt sl) {
  sl
    ..registerLazySingleton<BookmarksLocalDataSource>(
      () => BookmarksLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BookmarksRepository>(
      () => BookmarksRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetBookmarks(sl()))
    ..registerLazySingleton(() => const ToggleBookmark())
    ..registerLazySingleton(() => const RemoveBookmark())
    ..registerLazySingleton(() => const UpdateBookmarkNote())
    ..registerLazySingleton(() => SaveBookmarks(sl()))
    ..registerLazySingleton(
      () => BookmarksBloc(
        getBookmarks: sl(),
        toggleBookmark: sl(),
        removeBookmark: sl(),
        updateBookmarkNote: sl(),
        saveBookmarks: sl(),
      ),
    );
}
