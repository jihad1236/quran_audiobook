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
import 'package:quran_audiobook/features/explore/data/models/asma_name_model.dart';
import 'package:quran_audiobook/features/explore/data/repositories/asma_repository_impl.dart';
import 'package:quran_audiobook/features/explore/domain/entities/asma_name_entity.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_asma_names.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/get_daily_asma_names.dart';
import 'package:quran_audiobook/features/explore/domain/usecases/search_asma_names.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/asma_cubit.dart';
import 'package:quran_audiobook/features/explore/presentation/bloc/islamic_content_status.dart';
import 'package:quran_audiobook/features/explore/presentation/pages/names_page.dart';

class _MockAll extends Mock implements GetAsmaNames {}

class _MockSearch extends Mock implements SearchAsmaNames {}

class _MockDaily extends Mock implements GetDailyAsmaNames {}

class _MockRemote extends Mock implements IslamicContentRemoteDataSource {}

class _MockAsmaCubit extends MockCubit<AsmaState> implements AsmaCubit {}

AsmaName _n(int i) => AsmaName(
  number: '$i',
  arabic: 'الله',
  transliteration: 'Name $i',
  english: 'English $i',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const NoParams());
  });

  test('AsmaNameModel.fromJson handles numeric number and missing english', () {
    final m = AsmaNameModel.fromJson({
      'number': 2,
      'arabic': 'a',
      'transliteration': 't',
      'meaning': 'm',
    });
    expect(m.number, '2');
    expect(m.english, isNull);
    expect(m.meaning, 'm');
  });

  test('AsmaRepositoryImpl maps failures', () async {
    final remote = _MockRemote();
    final repo = AsmaRepositoryImpl(remote);
    when(() => remote.fetchAsmaNames()).thenAnswer((_) async => []);
    expect((await repo.getAll()).isRight(), isTrue);
    when(() => remote.fetchDailyAsmaNames(1))
        .thenThrow(const NetworkException('x'));
    expect(
      await repo.getDaily(1),
      const Left<Failure, List<AsmaName>>(NetworkFailure('x')),
    );
  });

  group('AsmaCubit', () {
    late _MockAll all;
    late _MockSearch search;
    late _MockDaily daily;

    setUp(() {
      all = _MockAll();
      search = _MockSearch();
      daily = _MockDaily();
      when(() => all(any())).thenAnswer((_) async => Right([_n(1), _n(2)]));
      when(() => search(any())).thenAnswer((_) async => const Right([]));
      when(() => daily(any())).thenAnswer((_) async => Right([_n(3)]));
    });

    AsmaCubit build() => AsmaCubit(
      getAll: all,
      search: search,
      getDaily: daily,
      clock: () => DateTime(2026, 12, 14), // Monday
    );

    blocTest<AsmaCubit, AsmaState>(
      'loads all names initially',
      build: build,
      wait: const Duration(milliseconds: 10),
      verify: (c) {
        expect(c.state.status, ContentStatus.success);
        expect(c.state.names.length, 2);
      },
    );

    blocTest<AsmaCubit, AsmaState>(
      "today's names use the weekday",
      build: build,
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.showToday();
      },
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        verify(() => daily(1)).called(1);
        expect(c.state.today, isTrue);
      },
    );

    blocTest<AsmaCubit, AsmaState>(
      'debounced search with no result is empty',
      build: build,
      act: (c) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        c.queryChanged('x');
        c.queryChanged('xy');
      },
      wait: const Duration(milliseconds: 600),
      verify: (c) {
        verify(() => search('xy')).called(1);
        expect(c.state.status, ContentStatus.empty);
      },
    );

    blocTest<AsmaCubit, AsmaState>(
      'failure => error',
      build: () {
        when(() => all(any()))
            .thenAnswer((_) async => const Left(ServerFailure('e')));
        return build();
      },
      wait: const Duration(milliseconds: 10),
      verify: (c) => expect(c.state.status, ContentStatus.error),
    );
  });

  for (final size in const [Size(390, 844), Size(820, 1180), Size(1440, 900)]) {
    testWidgets(
      'NamesPage no overflow at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final cubit = _MockAsmaCubit();
        when(() => cubit.state).thenReturn(
          AsmaState(
            status: ContentStatus.success,
            names: [for (var i = 1; i <= 99; i++) _n(i)],
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: BlocProvider<AsmaCubit>.value(
              value: cubit,
              child: const NamesPage(),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('NAME 1 OF 99'), findsOneWidget);
      },
    );
  }
}
