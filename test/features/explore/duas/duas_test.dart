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
import 'package:quran_audiobook/features/explore/data/models/dua_model.dart';
import 'package:quran_audiobook/features/explore/data/repositories/dua_repository_impl.dart';
import 'package:quran_audiobook/features/explore/domain/entities/dua_entity.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_dua_categories.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_dua_category_duas.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_random_dua.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/search_duas.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/dua_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/islamic_content_status.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/duas_page.dart';

class _MockCategories extends Mock implements GetDuaCategories {}

class _MockRandom extends Mock implements GetRandomDua {}

class _MockSearch extends Mock implements SearchDuas {}

class _MockCategoryDuas extends Mock implements GetDuaCategoryDuas {}

class _MockRemote extends Mock implements IslamicContentRemoteDataSource {}

class _MockDuaCubit extends MockCubit<DuaState> implements DuaCubit {}

const _dua = Dua(
  title: 'Morning',
  arabic: 'دعاء',
  transliteration: 'Dua',
  translation: 'A supplication',
  source: 'Hisn',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const NoParams());
  });

  test('DuaModel / DuaCategoryModel fromJson', () {
    final d = DuaModel.fromJson({'title': 't', 'arabic': 'a'});
    expect(d.source, isNull);
    expect(d.transliteration, '');
    final c = DuaCategoryModel.fromJson({'id': 'x', 'name': 'N', 'count': 3});
    expect(c.count, 3);
  });

  test('DuaRepositoryImpl maps success and failure', () async {
    final remote = _MockRemote();
    final repo = DuaRepositoryImpl(remote);
    when(() => remote.searchDuas('a')).thenAnswer(
      (_) async => [
        const DuaModel(
          title: 't',
          arabic: 'a',
          transliteration: '',
          translation: '',
        ),
      ],
    );
    expect((await repo.search('a')).isRight(), isTrue);
    when(() => remote.fetchRandomDua()).thenThrow(const ServerException('x'));
    expect(
      await repo.getRandom(),
      const Left<Failure, Dua>(ServerFailure('x')),
    );
  });

  group('DuaCubit', () {
    late _MockCategories categories;
    late _MockRandom random;
    late _MockSearch search;
    late _MockCategoryDuas categoryDuas;

    setUp(() {
      categories = _MockCategories();
      random = _MockRandom();
      search = _MockSearch();
      categoryDuas = _MockCategoryDuas();
      when(() => categories(any())).thenAnswer(
        (_) async =>
            const Right([DuaCategory(id: 'm', name: 'Morning', count: 2)]),
      );
      when(() => random(any())).thenAnswer((_) async => const Right(_dua));
      when(() => search(any())).thenAnswer((_) async => const Right([_dua]));
      when(() => categoryDuas(any())).thenAnswer((_) async => const Right([]));
    });

    DuaCubit build() => DuaCubit(
      getCategories: categories,
      getRandom: random,
      search: search,
      getCategoryDuas: categoryDuas,
    );

    blocTest<DuaCubit, DuaState>(
      'loads categories + random dua',
      build: build,
      wait: const Duration(milliseconds: 10),
      verify: (c) {
        expect(c.state.status, ContentStatus.success);
        expect(c.state.categories.length, 1);
      },
    );

    blocTest<DuaCubit, DuaState>(
      'selecting an empty category emits empty and clears the query',
      build: build,
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.selectCategory('m');
      },
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        expect(c.state.status, ContentStatus.empty);
        expect(c.state.query, '');
        expect(c.state.category, 'm');
      },
    );

    blocTest<DuaCubit, DuaState>(
      'debounced search; failure => error state',
      build: () {
        when(() => search(any()))
            .thenAnswer((_) async => const Left(NetworkFailure()));
        return build();
      },
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.queryChanged('a');
        c.queryChanged('ab');
      },
      wait: const Duration(milliseconds: 600),
      verify: (c) {
        verify(() => search('ab')).called(1);
        expect(c.state.status, ContentStatus.error);
      },
    );
  });

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets(
      'DuasPage no overflow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final cubit = _MockDuaCubit();
        when(() => cubit.state).thenReturn(
          DuaState(
            categories: const [DuaCategory(id: 'm', name: 'Morning', count: 2)],
            status: ContentStatus.success,
            items: List.filled(4, _dua),
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: BlocProvider<DuaCubit>.value(
              value: cubit,
              child: const DuasPage(),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Morning'), findsWidgets);
      },
    );
  }
}
