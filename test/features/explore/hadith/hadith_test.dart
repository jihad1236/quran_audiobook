import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/app/theme/app_theme.dart';
import 'package:quran_audiobook/core/error/exceptions.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';
import 'package:quran_audiobook/features/explore/data/datasources/islamic_content_remote_datasource.dart';
import 'package:quran_audiobook/features/explore/data/models/hadith_model.dart';
import 'package:quran_audiobook/features/explore/data/repositories/hadith_repository_impl.dart';
import 'package:quran_audiobook/features/explore/domain/entities/hadith_entity.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_hadith_by_number.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_hadith_collection_page.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_hadith_collections.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_random_hadith.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/search_hadith.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/hadith_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/islamic_content_status.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/hadith_page.dart';

class _MockCollections extends Mock implements GetHadithCollections {}

class _MockRandom extends Mock implements GetRandomHadith {}

class _MockSearch extends Mock implements SearchHadith {}

class _MockPage extends Mock implements GetHadithCollectionPage {}

class _MockByNumber extends Mock implements GetHadithByNumber {}

class _MockRemote extends Mock implements IslamicContentRemoteDataSource {}

class _MockHadithCubit extends MockCubit<HadithState> implements HadithCubit {}

const _h = Hadith(
  collectionName: 'Bukhari',
  number: '1',
  arabic: 'نص',
  english: 'Actions are by intentions',
  grade: 'Sahih',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SearchHadithParams(''));
    registerFallbackValue(const HadithCollectionPageParams('x', 1));
    registerFallbackValue(const HadithNumberParams('x', '1'));
  });

  group('HadithModel', () {
    test('fromJson maps fields and tolerates numbers/missing', () {
      final m = HadithModel.fromJson({
        'collection_name': 'Muslim',
        'hadithnumber': 5,
        'english': 'e',
      });
      expect(m.number, '5');
      expect(m.arabic, isNull);
      expect(m.grade, isNull);
      expect(m.collectionName, 'Muslim');
    });
  });

  group('HadithRepositoryImpl', () {
    final remote = _MockRemote();
    final repo = HadithRepositoryImpl(remote);

    test('returns Right on success', () async {
      when(() => remote.fetchRandomHadith()).thenAnswer(
        (_) async => const HadithModel(collectionName: 'a', number: '1'),
      );
      expect((await repo.getRandom()).isRight(), isTrue);
    });

    test('maps exceptions to failures', () async {
      when(() => remote.fetchHadithCollections())
          .thenThrow(const NetworkException('offline'));
      final r = await repo.getCollections();
      expect(
        r,
        const Left<Failure, List<HadithCollection>>(NetworkFailure('offline')),
      );
    });
  });

  group('HadithCubit', () {
    late _MockCollections collections;
    late _MockRandom random;
    late _MockSearch search;
    late _MockPage page;
    late _MockByNumber byNumber;

    const more = HadithPageData(items: [_h], total: 2, hasNext: true);
    const last = HadithPageData(items: [_h], total: 2);

    setUp(() {
      collections = _MockCollections();
      random = _MockRandom();
      search = _MockSearch();
      page = _MockPage();
      byNumber = _MockByNumber();
      when(() => byNumber(any())).thenAnswer((_) async => const Right(_h));
      when(() => collections(any())).thenAnswer(
        (_) async =>
            const Right([HadithCollection(key: 'bukhari', name: 'Bukhari')]),
      );
      when(() => random(any())).thenAnswer((_) async => const Right(_h));
      when(() => search(any())).thenAnswer((_) async => const Right(last));
      when(() => page(any())).thenAnswer((_) async => const Right(more));
    });

    HadithCubit build() => HadithCubit(
      getCollections: collections,
      getRandom: random,
      search: search,
      getCollectionPage: page,
      getByNumber: byNumber,
    );

    blocTest<HadithCubit, HadithState>(
      'loads collections and a random hadith on creation',
      build: build,
      wait: const Duration(milliseconds: 10),
      verify: (c) {
        expect(c.state.status, ContentStatus.success);
        expect(c.state.items, [_h]);
        expect(c.state.collections.length, 1);
      },
    );

    blocTest<HadithCubit, HadithState>(
      'selecting a collection loads page 1 then next page',
      build: build,
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.selectCollection('bukhari');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await c.loadMore();
      },
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        verify(() => page(const HadithCollectionPageParams('bukhari', 1)))
            .called(1);
        verify(() => page(const HadithCollectionPageParams('bukhari', 2)))
            .called(1);
        expect(c.state.page, 2);
        expect(c.state.items.length, 2);
      },
    );

    blocTest<HadithCubit, HadithState>(
      'keeps items when loading more fails, and retries the same page',
      build: build,
      act: (c) async {
        c.selectCollection('bukhari');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        when(() => page(any()))
            .thenAnswer((_) async => const Left(ServerFailure('boom')));
        await c.loadMore();
        expect(c.state.loadMoreFailed, isTrue);
        expect(c.state.items.length, 1);
        when(() => page(any())).thenAnswer((_) async => const Right(last));
        await c.loadMore();
        await c.loadMore(); // no next page: ignored
      },
      verify: (c) {
        verify(() => page(const HadithCollectionPageParams('bukhari', 2)))
            .called(2);
        expect(c.state.items.length, 2);
        expect(c.state.hasNext, isFalse);
      },
    );

    blocTest<HadithCubit, HadithState>(
      'a number inside a collection fetches that hadith; '
      'short text is not searched',
      build: build,
      act: (c) async {
        c.submitQuery('a');
        c.selectCollection('bukhari');
        c.submitQuery('402.2');
        await Future<void>.delayed(const Duration(milliseconds: 5));
      },
      verify: (c) {
        verify(() => byNumber(const HadithNumberParams('bukhari', '402.2')))
            .called(1);
        verifyNever(() => search(any()));
      },
    );

    blocTest<HadithCubit, HadithState>(
      'debounces typing into a single search',
      build: build,
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.queryChanged('m');
        c.queryChanged('me');
        c.queryChanged('mercy');
      },
      wait: const Duration(milliseconds: 600),
      verify: (c) {
        verify(() => search(any())).called(1);
        expect(c.state.query, 'mercy');
      },
    );

    blocTest<HadithCubit, HadithState>(
      'empty result gives empty status; failure gives error status',
      build: () {
        when(() => search(any()))
            .thenAnswer((_) async => const Right(HadithPageData(items: [])));
        return build();
      },
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.submitQuery('zzz');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        expect(c.state.status, ContentStatus.empty);
        when(() => search(any()))
            .thenAnswer((_) async => const Left(ServerFailure('boom')));
        c.submitQuery('yyy');
      },
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        expect(c.state.status, ContentStatus.error);
        expect(c.state.error, 'boom');
      },
    );
  });

  group('HadithPage responsive', () {
    for (final size in const [
      Size(390, 844),
      Size(820, 1180),
      Size(1440, 900),
    ]) {
      testWidgets(
        'no overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final cubit = _MockHadithCubit();
          when(() => cubit.state).thenReturn(
            HadithState(
              collections: const [HadithCollection(key: 'b', name: 'Bukhari')],
              collection: 'b',
              status: ContentStatus.success,
              items: List.filled(5, _h),
            ),
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              home: BlocProvider<HadithCubit>.value(
                value: cubit,
                child: const HadithPage(),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
