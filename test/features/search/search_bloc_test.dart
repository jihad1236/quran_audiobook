import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/search_ayats.dart';
import 'package:quran_audiobook/features/search/presentation/bloc/search/search_bloc.dart';

class _MockSearch extends Mock implements SearchAyats {}

void main() {
  late _MockSearch search;
  const hit = AyatEntity(
    id: 2255,
    surahId: 2,
    ayatNumber: 255,
    arabicText: 'a',
    transliteration: 't',
    englishTranslation: 'throne',
    banglaTranslation: '',
  );
  const debounce = Duration(milliseconds: 20);
  const wait = Duration(milliseconds: 120);

  setUp(() => search = _MockSearch());

  SearchBloc build() => SearchBloc(searchAyats: search, debounce: debounce);

  blocTest<SearchBloc, SearchState>(
    'rapid keystrokes fire a single request for the last query',
    setUp: () =>
        when(() => search('thr')).thenAnswer((_) async => const Right([hit])),
    build: build,
    act: (b) => b
      ..add(const ExecuteSearchEvent('t'))
      ..add(const ExecuteSearchEvent('th'))
      ..add(const ExecuteSearchEvent('thr')),
    wait: wait,
    verify: (b) {
      verify(() => search('thr')).called(1);
      verifyNever(() => search('t'));
      verifyNever(() => search('th'));
      expect(b.state.results, [hit]);
      expect(b.state.isLoading, isFalse);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'failure surfaces an error with no results',
    setUp: () =>
        when(() => search(any()))
            .thenAnswer((_) async => const Left(NetworkFailure())),
    build: build,
    act: (b) => b.add(const ExecuteSearchEvent('x')),
    wait: wait,
    verify: (b) {
      expect(b.state.error, const NetworkFailure().message);
      expect(b.state.results, isEmpty);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'clearing the field resets without a request',
    build: build,
    act: (b) => b
      ..add(const ExecuteSearchEvent('abc'))
      ..add(const ExecuteSearchEvent('  ')),
    wait: wait,
    expect: () => [
      const SearchState(query: 'abc', isLoading: true),
      const SearchState(),
    ],
    verify: (_) => verifyNever(() => search(any())),
  );
}
