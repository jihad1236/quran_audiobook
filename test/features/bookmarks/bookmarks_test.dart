import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/constants/storage_keys.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/bookmarks/data/datasources/bookmarks_local_datasource.dart';
import 'package:quran_audiobook/features/bookmarks/data/repositories/bookmarks_repository_impl.dart';
import 'package:quran_audiobook/features/bookmarks/domain/entities/bookmark_entity.dart';
import 'package:quran_audiobook/features/bookmarks/domain/usecases/get_bookmarks.dart';
import 'package:quran_audiobook/features/bookmarks/domain/usecases/remove_bookmark.dart';
import 'package:quran_audiobook/features/bookmarks/domain/usecases/save_bookmarks.dart';
import 'package:quran_audiobook/features/bookmarks/domain/usecases/toggle_bookmark.dart';
import 'package:quran_audiobook/features/bookmarks/domain/usecases/update_bookmark_note.dart';
import 'package:quran_audiobook/features/bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';

import '../fake_local_storage.dart';

class _MockGet extends Mock implements GetBookmarks {}

class _MockToggle extends Mock implements ToggleBookmark {}

class _MockRemove extends Mock implements RemoveBookmark {}

class _MockNote extends Mock implements UpdateBookmarkNote {}

class _MockSave extends Mock implements SaveBookmarks {}

final _a = BookmarkEntity(
  id: 'a',
  surahId: 1,
  surahName: 'Al-Fatihah',
  ayatNumber: 1,
  arabicSnippet: 'x',
  translationSnippet: 'y',
  createdAt: DateTime(2026),
);

void main() {
  setUpAll(() => registerFallbackValue(<BookmarkEntity>[]));

  group('BookmarksBloc', () {
    late _MockGet get;
    late _MockToggle toggle;
    late _MockRemove remove;
    late _MockNote note;
    late _MockSave save;

    setUp(() {
      get = _MockGet();
      toggle = _MockToggle();
      remove = _MockRemove();
      note = _MockNote();
      save = _MockSave();
      when(() => get()).thenReturn(Right([_a]));
      when(() => save(any())).thenAnswer((_) async => const Right(unit));
    });

    BookmarksBloc build() => BookmarksBloc(
      getBookmarks: get,
      toggleBookmark: toggle,
      removeBookmark: remove,
      updateBookmarkNote: note,
      saveBookmarks: save,
    );

    test('loads synchronously at creation', () {
      expect(build().state.items, [_a]);
    });

    test('falls back to empty on load failure', () {
      when(() => get()).thenReturn(const Left(CacheFailure()));
      expect(build().state.items, isEmpty);
    });

    blocTest<BookmarksBloc, BookmarksState>(
      'remove emits and persists',
      build: () {
        when(() => remove([_a], 'a')).thenReturn(const []);
        return build();
      },
      act: (b) => b.add(const RemoveBookmarkEvent('a')),
      expect: () => [const BookmarksState()],
      verify: (_) => verify(() => save(const [])).called(1),
    );

    blocTest<BookmarksBloc, BookmarksState>(
      'update note emits updated list',
      build: () {
        final updated = [_a.copyWith(note: 'n')];
        when(() => note([_a], 'a', 'n')).thenReturn(updated);
        return build();
      },
      act: (b) => b.add(const UpdateBookmarkNoteEvent('a', 'n')),
      expect: () => [
        BookmarksState(items: [_a.copyWith(note: 'n')]),
      ],
    );

    blocTest<BookmarksBloc, BookmarksState>(
      'save failure does not crash and state still updates',
      build: () {
        when(() => remove([_a], 'a')).thenReturn(const []);
        when(() => save(any()))
            .thenAnswer((_) async => const Left(CacheFailure()));
        return build();
      },
      act: (b) => b.add(const RemoveBookmarkEvent('a')),
      expect: () => [const BookmarksState()],
    );

    blocTest<BookmarksBloc, BookmarksState>(
      'filter collection',
      build: build,
      act: (b) => b.add(const FilterBookmarksCollectionEvent('Gratitude')),
      expect: () => [
        BookmarksState(items: [_a], selectedCollection: 'Gratitude'),
      ],
    );
  });

  group('use cases', () {
    test('toggle adds then removes', () {
      final uc = ToggleBookmark(clock: () => DateTime(2026, 1, 2));
      ToggleBookmarkParams p(List<BookmarkEntity> cur) => ToggleBookmarkParams(
        current: cur,
        surahId: 2,
        surahName: 'Al-Baqarah',
        ayatNumber: 3,
        arabicText: 'ar',
        translation: 'en',
      );
      final added = uc(p([_a]));
      expect(added.first.id, 'bm_2_3');
      expect(added.first.createdAt, DateTime(2026, 1, 2));
      expect(added.length, 2);
      expect(uc(p(added)), [_a]);
    });

    test('update note changes only the target', () {
      final out = const UpdateBookmarkNote()([_a], 'a', 'hello');
      expect(out.single.note, 'hello');
    });
  });

  group('data layer', () {
    test('returns seeded defaults when nothing saved', () {
      final repo = BookmarksRepositoryImpl(
        BookmarksLocalDataSourceImpl(FakeLocalStorage()),
      );
      final items = repo.getBookmarks().getOrElse(() => []);
      expect(items.map((e) => e.id), ['bm_1', 'bm_2', 'bm_3']);
    });

    test('round-trips through storage', () async {
      final storage = FakeLocalStorage();
      final repo = BookmarksRepositoryImpl(
        BookmarksLocalDataSourceImpl(storage),
      );
      final r = await repo.saveBookmarks([_a.copyWith(note: 'n')]);
      expect(r.isRight(), isTrue);
      expect(storage.data.containsKey(StorageKeys.bookmarks), isTrue);
      final back = repo.getBookmarks().getOrElse(() => []);
      expect(back.single.props, _a.copyWith(note: 'n').props);
    });

    test('corrupt data maps to CacheFailure', () {
      final repo = BookmarksRepositoryImpl(
        BookmarksLocalDataSourceImpl(
          FakeLocalStorage({StorageKeys.bookmarks: '{oops'}),
        ),
      );
      expect(
        repo.getBookmarks().fold((f) => f, (_) => null),
        isA<CacheFailure>(),
      );
    });
  });
}
