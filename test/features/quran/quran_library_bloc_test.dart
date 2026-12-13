import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/quran/domain/entities/library_prefs_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_surahs.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/library_prefs_usecases.dart';
import 'package:quran_audiobook/features/quran/presentation/bloc/quran_library/quran_library_bloc.dart';

class _MockGetSurahs extends Mock implements GetSurahs {}

class _MockLoadPrefs extends Mock implements LoadLibraryPrefs {}

class _MockSaveFavorites extends Mock implements SaveFavoriteSurahs {}

class _MockSaveRecents extends Mock implements SaveRecentSurahs {}

const _fatiha = SurahEntity(
  id: 1,
  nameArabic: 'الفاتحة',
  nameEnglish: 'Al-Fatihah',
  nameBangla: 'আল-ফাতিহা',
  revelationType: RevelationType.makki,
  totalAyat: 7,
);
const _baqarah = SurahEntity(
  id: 2,
  nameArabic: 'البقرة',
  nameEnglish: 'Al-Baqarah',
  nameBangla: 'আল-বাকারা',
  revelationType: RevelationType.madani,
  totalAyat: 286,
);

void main() {
  late _MockGetSurahs getSurahs;
  late _MockLoadPrefs loadPrefs;
  late _MockSaveFavorites saveFavorites;
  late _MockSaveRecents saveRecents;

  setUp(() {
    getSurahs = _MockGetSurahs();
    loadPrefs = _MockLoadPrefs();
    saveFavorites = _MockSaveFavorites();
    saveRecents = _MockSaveRecents();
    when(() => loadPrefs())
        .thenReturn(const LibraryPrefsEntity(favorites: {1}, recents: [2]));
    when(() => saveFavorites(any())).thenAnswer((_) async {});
    when(() => saveRecents(any())).thenAnswer((_) async {});
  });

  QuranLibraryBloc build() => QuranLibraryBloc(
    getSurahs: getSurahs,
    loadPrefs: loadPrefs,
    saveFavorites: saveFavorites,
    saveRecents: saveRecents,
    initialSurahs: const [_fatiha],
  );

  test('starts seeded with saved prefs and bundled surahs', () {
    final bloc = build();
    expect(bloc.state.favoriteSurahIds, {1});
    expect(bloc.state.recentSurahIds, [2]);
    expect(bloc.state.surahById(1), _fatiha);
    expect(bloc.state.surahById(2), isNull);
  });

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'load success replaces surahs',
    setUp: () =>
        when(() => getSurahs(const NoParams()))
            .thenAnswer((_) async => const Right([_fatiha, _baqarah])),
    build: build,
    act: (b) => b.add(const LoadSurahsEvent()),
    verify: (b) {
      expect(b.state.isLoading, isFalse);
      expect(b.state.allSurahs, hasLength(2));
      expect(b.state.filteredSurahs, hasLength(2));
    },
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'load failure keeps seed and exposes the error',
    setUp: () =>
        when(() => getSurahs(const NoParams()))
            .thenAnswer((_) async => const Left(NetworkFailure())),
    build: build,
    act: (b) => b.add(const LoadSurahsEvent()),
    verify: (b) {
      expect(b.state.error, const NetworkFailure().message);
      expect(b.state.allSurahs, [_fatiha]);
    },
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'toggle favorite persists',
    build: build,
    act: (b) => b.add(const ToggleFavoriteSurahEvent(2)),
    verify: (b) {
      expect(b.state.favoriteSurahIds, {1, 2});
      verify(() => saveFavorites({1, 2})).called(1);
    },
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'mark recent moves id to front and persists',
    build: build,
    act: (b) => b
      ..add(const MarkSurahRecentEvent(1))
      ..add(const MarkSurahRecentEvent(2)),
    verify: (b) {
      expect(b.state.recentSurahIds, [2, 1]);
      verify(() => saveRecents([2, 1])).called(1);
    },
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'filters by revelation, favorites and search',
    setUp: () =>
        when(() => getSurahs(const NoParams()))
            .thenAnswer((_) async => const Right([_fatiha, _baqarah])),
    build: build,
    act: (b) async {
      b.add(const LoadSurahsEvent());
      await Future<void>.delayed(Duration.zero);
      b.add(const FilterSurahsEvent(SurahFilter.madani));
    },
    verify: (b) => expect(b.state.filteredSurahs, [_baqarah]),
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'favorites filter combined with search',
    build: build,
    act: (b) => b
      ..add(const FilterSurahsEvent(SurahFilter.favorites))
      ..add(const SearchSurahsEvent('fatih')),
    verify: (b) => expect(b.state.filteredSurahs, [_fatiha]),
  );

  blocTest<QuranLibraryBloc, QuranLibraryState>(
    'sync downloaded drives the downloaded filter',
    build: build,
    act: (b) => b
      ..add(const SyncDownloadedSurahsEvent({1}))
      ..add(const FilterSurahsEvent(SurahFilter.downloaded)),
    verify: (b) => expect(b.state.filteredSurahs, [_fatiha]),
  );
}
