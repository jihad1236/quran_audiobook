import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quran_audiobook/core/error/failures.dart';
import 'package:quran_audiobook/features/audio_player/domain/engine/audio_playback_engine.dart';
import 'package:quran_audiobook/features/audio_player/domain/entities/initial_playback.dart';
import 'package:quran_audiobook/features/audio_player/domain/entities/playback_source.dart';
import 'package:quran_audiobook/features/audio_player/domain/entities/player_preferences.dart';
import 'package:quran_audiobook/features/audio_player/domain/usecases/load_initial_playback.dart';
import 'package:quran_audiobook/features/audio_player/domain/usecases/resolve_playback_source.dart';
import 'package:quran_audiobook/features/audio_player/domain/usecases/save_player_preferences.dart';
import 'package:quran_audiobook/features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import 'package:quran_audiobook/features/quran/domain/entities/ayat_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/reciter_entity.dart';
import 'package:quran_audiobook/features/quran/domain/entities/surah_entity.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_surah_ayats.dart';
import 'package:quran_audiobook/features/quran/domain/usecases/get_surahs.dart';
import 'package:quran_audiobook/core/usecase/usecase.dart';

class MockLoadInitial extends Mock implements LoadInitialPlayback {}

class MockGetSurahAyats extends Mock implements GetSurahAyats {}

class MockGetSurahs extends Mock implements GetSurahs {}

class MockResolve extends Mock implements ResolvePlaybackSource {}

class MockSave extends Mock implements SavePlayerPreferences {}

class FakeEngine implements AudioPlaybackEngine {
  final position = StreamController<Duration>.broadcast();
  final duration = StreamController<Duration>.broadcast();
  final completion = StreamController<void>.broadcast();
  final calls = <String>[];
  bool failPlay = false;
  bool disposed = false;

  @override
  Stream<Duration> get positionStream => position.stream;
  @override
  Stream<Duration> get durationStream => duration.stream;
  @override
  Stream<void> get completionStream => completion.stream;

  @override
  Future<void> playUrl(String url) async {
    if (failPlay) throw Exception('boom');
    calls.add('url:$url');
  }

  @override
  Future<void> playFile(String path) async => calls.add('file:$path');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> resume() async => calls.add('resume');
  @override
  Future<void> seek(Duration p) async => calls.add('seek:${p.inSeconds}');
  @override
  Future<void> setSpeed(double s) async => calls.add('speed:$s');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> dispose() async => disposed = true;
}

const _surah = SurahEntity(
  id: 1,
  nameArabic: 'ا',
  nameEnglish: 'Al-Fatihah',
  nameBangla: 'ফা',
  revelationType: RevelationType.makki,
  totalAyat: 3,
);

SurahEntity _otherSurah(int id) => SurahEntity(
  id: id,
  nameArabic: 'ا',
  nameEnglish: 'Surah $id',
  nameBangla: 'ফা',
  revelationType: RevelationType.makki,
  totalAyat: 3,
);

AyatEntity _ayat(int n) => AyatEntity(
  id: n,
  surahId: 1,
  ayatNumber: n,
  arabicText: 'a$n',
  transliteration: 't',
  englishTranslation: 'e',
  banglaTranslation: 'b',
  audioUrl: 'http://x/$n.mp3',
);

const _reciter = ReciterEntity(
  id: '7',
  name: 'R',
  style: 's',
  description: 'd',
);

void main() {
  late FakeEngine engine;
  late MockLoadInitial load;
  late MockGetSurahAyats getAyats;
  late MockResolve resolve;
  late MockGetSurahs getSurahs;
  late MockSave save;

  setUpAll(() {
    registerFallbackValue(const GetSurahAyatsParams(1));
    registerFallbackValue(
      ResolvePlaybackSourceParams(reciterId: '1', ayat: _ayat(1)),
    );
    registerFallbackValue(const NoParams());
    registerFallbackValue(const PlayerPreferences());
  });

  setUp(() {
    engine = FakeEngine();
    load = MockLoadInitial();
    getAyats = MockGetSurahAyats();
    resolve = MockResolve();
    getSurahs = MockGetSurahs();
    when(() => getSurahs(any())).thenAnswer(
      (_) async => Right([
        _surah,
        for (final id in [2, 114]) _otherSurah(id),
      ]),
    );
    save = MockSave();
    when(() => save(any())).thenAnswer((_) async => const Right(unit));
    when(() => getAyats(any()))
        .thenAnswer((_) async => Right([_ayat(1), _ayat(2), _ayat(3)]));
    when(() => resolve(any())).thenAnswer((i) async {
      final p = i.positionalArguments.first as ResolvePlaybackSourceParams;
      return Right(PlaybackSource.remote(p.ayat.audioUrl));
    });
  });

  AudioPlayerBloc build() => AudioPlayerBloc(
    engine: engine,
    loadInitialPlayback: load,
    getSurahs: getSurahs,
    getSurahAyats: getAyats,
    resolveSource: resolve,
    savePreferences: save,
  );

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('init restores saved playback, mode, memorization, position, and sleep timer', () async {
    when(() => load(any())).thenAnswer(
      (_) async => Right(
        InitialPlayback(
          reciters: const [_reciter],
          reciter: _reciter,
          surah: _surah,
          ayats: [_ayat(1), _ayat(2)],
          ayatIndex: 1,
          speed: 1.5,
          mode: PlaybackMode.memorization,
          memStartAyat: 2,
          memEndAyat: 6,
          memRepeatPerAyat: 5,
          positionSeconds: 12,
          sleepTimerMinutes: 10,
        ),
      ),
    );
    final bloc = build()..add(const InitAudioPlayerEvent());
    await settle();
    expect(bloc.state.currentSurah, _surah);
    expect(bloc.state.currentAyatIndex, 1);
    expect(bloc.state.speed, 1.5);
    expect(bloc.state.selectedReciter, _reciter);
    expect(bloc.state.mode, PlaybackMode.memorization);
    expect(bloc.state.memStartAyat, 2);
    expect(bloc.state.memEndAyat, 6);
    expect(bloc.state.memRepeatPerAyat, 5);
    expect(bloc.state.positionSeconds, 12);
    expect(bloc.state.sleepTimerMinutes, 10);
    expect(bloc.state.isPlaying, false);
    await bloc.close();
  });

  test('init failure surfaces the error', () async {
    when(() => load(any()))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    final bloc = build()..add(const InitAudioPlayerEvent());
    await settle();
    expect(bloc.state.error, const NetworkFailure().message);
    await bloc.close();
  });

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'PlaySurahEvent streams the first ayah',
    build: build,
    act: (b) => b.add(const PlaySurahEvent(_surah)),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.isPlaying, true);
      expect(b.state.isLoading, false);
      expect(b.state.currentAyat?.ayatNumber, 1);
      expect(engine.calls, ['stop', 'speed:1.0', 'url:http://x/1.mp3']);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'local file source uses playFile',
    build: build,
    setUp: () => when(() => resolve(any())).thenAnswer(
      (_) async => const Right(PlaybackSource.localFile('/tmp/1.mp3')),
    ),
    act: (b) => b.add(const PlaySurahEvent(_surah)),
    wait: const Duration(milliseconds: 20),
    verify: (_) => expect(engine.calls.last, 'file:/tmp/1.mp3'),
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'next and previous move between ayahs while playing',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah));
      await settle();
      b.add(const NextAyatEvent());
      await settle();
      expect(b.state.currentAyat?.ayatNumber, 2);
      b.add(const PreviousAyatEvent());
      await settle();
    },
    verify: (b) {
      expect(b.state.currentAyat?.ayatNumber, 1);
      expect(b.state.isPlaying, true);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'auto play and next/previous cross into neighbouring surahs',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah, startAyatNumber: 3));
      await settle();
      engine.completion.add(null);
      await settle();
      expect(b.state.currentSurah?.id, 2);
      expect(b.state.currentAyat?.ayatNumber, 1);
      expect(b.state.isPlaying, true);
      b.add(const PreviousAyatEvent());
      await settle();
      expect(b.state.currentSurah?.id, 1);
      expect(b.state.currentAyat?.ayatNumber, 3);
      b.add(const NextAyatEvent());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.currentSurah?.id, 2);
      expect(b.state.isPlaying, true);
      expect(b.state.isLoading, false);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'is active only while listening: paused stays, dismiss hides',
    build: build,
    act: (b) async {
      expect(b.state.isActive, false);
      b.add(const PlaySurahEvent(_surah));
      await settle();
      expect(b.state.isActive, true);
      b.add(const TogglePlayPauseEvent());
      await settle();
      expect(b.state.isActive, true);
      b.add(const DismissPlayerEvent());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.isActive, false);
      expect(b.state.isPlaying, false);
      expect(engine.calls.last, 'stop');
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'the last ayah of the Quran stops playback',
    build: build,
    act: (b) async {
      b.add(PlaySurahEvent(_otherSurah(114), startAyatNumber: 3));
      await settle();
      engine.completion.add(null);
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.isPlaying, false);
      expect(b.state.isActive, false);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'auto play off stops after the ayah; next still plays',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah));
      await settle();
      b.add(const ChangePlaybackModeEvent(PlaybackMode.individualAyat));
      await settle();
      expect(b.state.autoPlay, false);
      engine.completion.add(null);
      await settle();
      expect(b.state.isPlaying, false);
      expect(b.state.currentAyat?.ayatNumber, 1);
      b.add(const NextAyatEvent());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.currentAyat?.ayatNumber, 2);
      expect(b.state.isPlaying, true);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'sleep at end of surah does not continue into the next one',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah, startAyatNumber: 3));
      b.add(const SetSleepTimerEvent(1, atSurahEnd: true));
      await settle();
      engine.completion.add(null);
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.currentSurah?.id, 1);
      expect(b.state.isPlaying, false);
      expect(b.state.sleepTimerMinutes, isNull);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'completion advances in sequential mode and loops in fullSurah',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah, startAyatNumber: 2));
      await settle();
      engine.completion.add(null);
      await settle();
      expect(b.state.currentAyat?.ayatNumber, 3);
      b.add(const ChangePlaybackModeEvent(PlaybackMode.fullSurah));
      engine.completion.add(null);
      await settle();
    },
    verify: (b) {
      expect(b.state.mode, PlaybackMode.fullSurah);
      expect(b.state.currentAyat?.ayatNumber, 1);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'memorization repeats each ayah the configured number of times',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah));
      await settle();
      b.add(
        const ConfigureMemorizationRangeEvent(
          startAyat: 1,
          endAyat: 2,
          repeatPerAyat: 2,
        ),
      );
      engine.completion.add(null);
      await settle();
      expect(b.state.memCurrentRepeat, 2);
      expect(b.state.currentAyat?.ayatNumber, 1);
      engine.completion.add(null);
      await settle();
    },
    verify: (b) {
      expect(b.state.mode, PlaybackMode.memorization);
      expect(b.state.currentAyat?.ayatNumber, 2);
      expect(b.state.memCurrentRepeat, 1);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'speed change updates state, engine and persists',
    build: build,
    act: (b) => b.add(const ChangeSpeedEvent(1.5)),
    expect: () => [
      isA<AudioPlayerState>().having((s) => s.speed, 'speed', 1.5),
    ],
    verify: (_) {
      expect(engine.calls, contains('speed:1.5'));
      verify(() => save(any())).called(1);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'pause then toggle resumes without reloading',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah));
      await settle();
      b.add(const TogglePlayPauseEvent());
      await settle();
      b.add(const TogglePlayPauseEvent());
    },
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.isPlaying, true);
      expect(engine.calls.where((c) => c.startsWith('url:')).length, 1);
      expect(engine.calls, containsAllInOrder(['pause', 'resume']));
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'position ticks only emit when the second changes',
    build: build,
    act: (b) async {
      b.add(const PlaySurahEvent(_surah));
      await settle();
      for (final ms in [100, 400, 900, 1000, 1200, 1900, 2000]) {
        engine.position.add(Duration(milliseconds: ms));
      }
      await settle();
    },
    verify: (b) => expect(b.state.positionSeconds, 2),
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'engine failure sets an error and stops playing',
    build: build,
    setUp: () => engine.failPlay = true,
    act: (b) => b.add(const PlaySurahEvent(_surah)),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.isPlaying, false);
      expect(b.state.error, contains('Could not play audio'));
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'unresolvable source reports the failure message',
    build: build,
    setUp: () =>
        when(() => resolve(any()))
            .thenAnswer((_) async => const Left(UnsupportedFailure('nope'))),
    act: (b) => b.add(const PlaySurahEvent(_surah)),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.error, 'nope');
      expect(b.state.isPlaying, false);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'failing to load ayahs emits an error and keeps state',
    build: build,
    setUp: () =>
        when(() => getAyats(any()))
            .thenAnswer((_) async => const Left(NetworkFailure())),
    act: (b) => b.add(const PlaySurahEvent(_surah)),
    wait: const Duration(milliseconds: 20),
    verify: (b) {
      expect(b.state.error, const NetworkFailure().message);
      expect(b.state.currentSurah, isNull);
    },
  );

  blocTest<AudioPlayerBloc, AudioPlayerState>(
    'sleep timer can be set and cleared',
    build: build,
    act: (b) {
      b.add(const SetSleepTimerEvent(15));
      b.add(const SetSleepTimerEvent(null));
    },
    expect: () => [
      isA<AudioPlayerState>().having((s) => s.sleepTimerMinutes, 'm', 15),
      isA<AudioPlayerState>().having((s) => s.sleepTimerMinutes, 'm', null),
    ],
  );

  test('close cancels streams and disposes the engine', () async {
    final bloc = build();
    await bloc.close();
    expect(engine.disposed, true);
    expect(engine.position.hasListener, false);
  });
}
