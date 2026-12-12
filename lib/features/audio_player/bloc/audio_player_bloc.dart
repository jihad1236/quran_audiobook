import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/services/audio_storage.dart';
import '../../../data/models/ayat_model.dart';
import '../../../data/models/reciter_model.dart';
import '../../../data/models/surah_model.dart';
import '../../../data/repositories/quran_repository.dart';

enum PlaybackMode {
  fullSurah,
  individualAyat,
  sequentialAyat,
  repeatAyat,
  memorization,
}

sealed class AudioPlayerEvent extends Equatable {
  const AudioPlayerEvent();
  @override
  List<Object?> get props => [];
}

class InitAudioPlayerEvent extends AudioPlayerEvent {
  const InitAudioPlayerEvent();
}

class PlaySurahEvent extends AudioPlayerEvent {
  const PlaySurahEvent(this.surah, {this.startAyatNumber = 1});
  final SurahModel surah;
  final int startAyatNumber;
  @override
  List<Object?> get props => [surah, startAyatNumber];
}

class PlayAyatEvent extends AudioPlayerEvent {
  const PlayAyatEvent(this.surah, this.ayatNumber);
  final SurahModel surah;
  final int ayatNumber;
  @override
  List<Object?> get props => [surah, ayatNumber];
}

class TogglePlayPauseEvent extends AudioPlayerEvent {
  const TogglePlayPauseEvent();
}

class NextAyatEvent extends AudioPlayerEvent {
  const NextAyatEvent();
}

class PreviousAyatEvent extends AudioPlayerEvent {
  const PreviousAyatEvent();
}

class SeekAudioEvent extends AudioPlayerEvent {
  const SeekAudioEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class ChangeSpeedEvent extends AudioPlayerEvent {
  const ChangeSpeedEvent(this.speed);
  final double speed;
  @override
  List<Object?> get props => [speed];
}

class ChangePlaybackModeEvent extends AudioPlayerEvent {
  const ChangePlaybackModeEvent(this.mode);
  final PlaybackMode mode;
  @override
  List<Object?> get props => [mode];
}

class ConfigureMemorizationRangeEvent extends AudioPlayerEvent {
  const ConfigureMemorizationRangeEvent({
    required this.startAyat,
    required this.endAyat,
    required this.repeatPerAyat,
  });
  final int startAyat;
  final int endAyat;
  final int repeatPerAyat;
  @override
  List<Object?> get props => [startAyat, endAyat, repeatPerAyat];
}

class SelectReciterEvent extends AudioPlayerEvent {
  const SelectReciterEvent(this.reciter);
  final ReciterModel reciter;
  @override
  List<Object?> get props => [reciter];
}

class ToggleFavoriteReciterEvent extends AudioPlayerEvent {
  const ToggleFavoriteReciterEvent(this.reciterId);
  final String reciterId;
  @override
  List<Object?> get props => [reciterId];
}

class SetSleepTimerEvent extends AudioPlayerEvent {
  const SetSleepTimerEvent(this.minutes);
  final int? minutes;
  @override
  List<Object?> get props => [minutes];
}

class _PositionEvent extends AudioPlayerEvent {
  const _PositionEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class _DurationEvent extends AudioPlayerEvent {
  const _DurationEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class _CompleteEvent extends AudioPlayerEvent {
  const _CompleteEvent();
}

class AudioPlayerState extends Equatable {
  const AudioPlayerState({
    this.currentSurah,
    this.ayats = const [],
    this.currentAyatIndex = 0,
    this.isPlaying = false,
    this.isLoading = false,
    this.error,
    this.positionSeconds = 0,
    this.durationSeconds,
    this.speed = 1.0,
    this.mode = PlaybackMode.sequentialAyat,
    this.reciters = const [],
    this.selectedReciter,
    this.sleepTimerMinutes,
    this.memStartAyat = 1,
    this.memEndAyat = 5,
    this.memRepeatPerAyat = 3,
    this.memCurrentRepeat = 1,
  });

  final SurahModel? currentSurah;
  final List<AyatModel> ayats;
  final int currentAyatIndex;
  final bool isPlaying;
  final bool isLoading;
  final String? error;
  final int positionSeconds;

  /// Real duration reported by the audio engine (null until known).
  final int? durationSeconds;
  final double speed;
  final PlaybackMode mode;
  final List<ReciterModel> reciters;
  final ReciterModel? selectedReciter;
  final int? sleepTimerMinutes;
  final int memStartAyat;
  final int memEndAyat;
  final int memRepeatPerAyat;
  final int memCurrentRepeat;

  AyatModel? get currentAyat =>
      ayats.isNotEmpty && currentAyatIndex < ayats.length
      ? ayats[currentAyatIndex]
      : null;

  int get currentAyatDuration {
    final d = durationSeconds ?? currentAyat?.durationSeconds ?? 6;
    return d <= 0 ? 1 : d;
  }

  double get progress =>
      (positionSeconds / currentAyatDuration).clamp(0.0, 1.0);

  String get modeLabel => switch (mode) {
    PlaybackMode.fullSurah => 'Full Surah',
    PlaybackMode.individualAyat => 'Single Ayat',
    PlaybackMode.sequentialAyat => 'Sequential',
    PlaybackMode.repeatAyat => 'Repeat Ayat',
    PlaybackMode.memorization => 'Memorization',
  };

  AudioPlayerState copyWith({
    SurahModel? currentSurah,
    List<AyatModel>? ayats,
    int? currentAyatIndex,
    bool? isPlaying,
    bool? isLoading,
    String? error,
    bool clearError = false,
    int? positionSeconds,
    int? durationSeconds,
    bool clearDuration = false,
    double? speed,
    PlaybackMode? mode,
    List<ReciterModel>? reciters,
    ReciterModel? selectedReciter,
    int? sleepTimerMinutes,
    bool clearSleepTimer = false,
    int? memStartAyat,
    int? memEndAyat,
    int? memRepeatPerAyat,
    int? memCurrentRepeat,
  }) => AudioPlayerState(
    currentSurah: currentSurah ?? this.currentSurah,
    ayats: ayats ?? this.ayats,
    currentAyatIndex: currentAyatIndex ?? this.currentAyatIndex,
    isPlaying: isPlaying ?? this.isPlaying,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : (error ?? this.error),
    positionSeconds: positionSeconds ?? this.positionSeconds,
    durationSeconds: clearDuration
        ? null
        : (durationSeconds ?? this.durationSeconds),
    speed: speed ?? this.speed,
    mode: mode ?? this.mode,
    reciters: reciters ?? this.reciters,
    selectedReciter: selectedReciter ?? this.selectedReciter,
    sleepTimerMinutes: clearSleepTimer
        ? null
        : (sleepTimerMinutes ?? this.sleepTimerMinutes),
    memStartAyat: memStartAyat ?? this.memStartAyat,
    memEndAyat: memEndAyat ?? this.memEndAyat,
    memRepeatPerAyat: memRepeatPerAyat ?? this.memRepeatPerAyat,
    memCurrentRepeat: memCurrentRepeat ?? this.memCurrentRepeat,
  );

  @override
  List<Object?> get props => [
    currentSurah,
    ayats,
    currentAyatIndex,
    isPlaying,
    isLoading,
    error,
    positionSeconds,
    durationSeconds,
    speed,
    mode,
    reciters,
    selectedReciter,
    sleepTimerMinutes,
    memStartAyat,
    memEndAyat,
    memRepeatPerAyat,
    memCurrentRepeat,
  ];
}

/// Real playback via `audioplayers`: each Ayat is a separate audio file,
/// streamed from the API or read from disk when downloaded.
class AudioPlayerBloc extends Bloc<AudioPlayerEvent, AudioPlayerState> {
  AudioPlayerBloc({required QuranRepository repository})
    : _repository = repository,
      super(const AudioPlayerState()) {
    on<InitAudioPlayerEvent>(_onInit);
    on<PlaySurahEvent>(_onPlaySurah);
    on<PlayAyatEvent>(_onPlayAyat);
    on<TogglePlayPauseEvent>(_onTogglePlayPause);
    on<NextAyatEvent>(_onNext);
    on<PreviousAyatEvent>(_onPrevious);
    on<SeekAudioEvent>(_onSeek);
    on<ChangeSpeedEvent>(_onChangeSpeed);
    on<ChangePlaybackModeEvent>(_onChangeMode);
    on<ConfigureMemorizationRangeEvent>(_onConfigureMemorization);
    on<SelectReciterEvent>(_onSelectReciter);
    on<ToggleFavoriteReciterEvent>(_onToggleFavoriteReciter);
    on<SetSleepTimerEvent>(_onSetSleepTimer);
    on<_PositionEvent>(_onPosition);
    on<_DurationEvent>(_onDuration);
    on<_CompleteEvent>(_onComplete);

    _subs.add(
      _player.onPositionChanged.listen((d) {
        if (!isClosed) add(_PositionEvent(d.inSeconds));
      }),
    );
    _subs.add(
      _player.onDurationChanged.listen((d) {
        if (!isClosed && d.inSeconds > 0) add(_DurationEvent(d.inSeconds));
      }),
    );
    _subs.add(
      _player.onPlayerComplete.listen((_) {
        if (!isClosed) add(const _CompleteEvent());
      }),
    );
  }

  final QuranRepository _repository;
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _sleepTimer;

  /// True when the engine holds the current Ayat and can simply resume.
  bool _loaded = false;

  /// Guards against stale async work when the user skips quickly.
  int _token = 0;

  String get _reciterId => state.selectedReciter?.id ?? '1';

  Future<void> _onInit(
    InitAudioPlayerEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final reciters = await _repository.fetchReciters();
    final initialSurah = QuranDummyData.surahs.first;
    final ayats = await _repository.fetchSurahAyats(
      initialSurah.id,
      reciterId: reciters.first.id,
    );
    emit(
      state.copyWith(
        currentSurah: initialSurah,
        ayats: ayats,
        currentAyatIndex: 0,
        reciters: reciters,
        selectedReciter: reciters.first,
      ),
    );
  }

  /// Starts (or restarts) playback of the current Ayat.
  Future<void> _playCurrent(Emitter<AudioPlayerState> emit) async {
    final surah = state.currentSurah;
    final ayat = state.currentAyat;
    if (surah == null || ayat == null) return;
    final token = ++_token;
    emit(
      state.copyWith(
        isPlaying: true,
        isLoading: true,
        positionSeconds: 0,
        clearDuration: true,
        clearError: true,
      ),
    );
    try {
      final local = await AudioStorage.instance.localAyahPath(
        _reciterId,
        surah.id,
        ayat.ayatNumber,
      );
      if (token != _token) return;
      final Source source;
      if (local != null) {
        source = DeviceFileSource(local);
      } else if (ayat.audioUrl.isNotEmpty) {
        source = UrlSource(ayat.audioUrl);
      } else {
        throw StateError('Audio is not available offline for this Ayat.');
      }
      await _player.stop();
      await _player.setPlaybackRate(state.speed);
      await _player.play(source);
      if (token != _token) return;
      _loaded = true;
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      if (token != _token) return;
      _loaded = false;
      emit(
        state.copyWith(
          isPlaying: false,
          isLoading: false,
          error: e is StateError
              ? e.message
              : 'Could not play audio. Check your connection.',
        ),
      );
    }
  }

  Future<void> _pause(Emitter<AudioPlayerState> emit) async {
    _token++;
    try {
      await _player.pause();
    } catch (_) {}
    emit(state.copyWith(isPlaying: false, isLoading: false));
  }

  Future<void> _stopAtEnd(Emitter<AudioPlayerState> emit) async {
    _token++;
    _loaded = false;
    try {
      await _player.stop();
    } catch (_) {}
    emit(
      state.copyWith(isPlaying: false, isLoading: false, positionSeconds: 0),
    );
  }

  Future<void> _onPlaySurah(
    PlaySurahEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final ayats = await _repository.fetchSurahAyats(
      event.surah.id,
      reciterId: _reciterId,
    );
    final idx = (event.startAyatNumber - 1).clamp(0, ayats.length - 1);
    emit(
      state.copyWith(
        currentSurah: event.surah,
        ayats: ayats,
        currentAyatIndex: idx,
        memCurrentRepeat: 1,
      ),
    );
    await _playCurrent(emit);
  }

  Future<void> _onPlayAyat(
    PlayAyatEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final sameSurah = state.currentSurah?.id == event.surah.id;
    final ayats = sameSurah
        ? state.ayats
        : await _repository.fetchSurahAyats(
            event.surah.id,
            reciterId: _reciterId,
          );
    final idx = (event.ayatNumber - 1).clamp(0, ayats.length - 1);
    final isSameAyat = sameSurah && state.currentAyatIndex == idx;

    if (isSameAyat && state.isPlaying) {
      await _pause(emit);
      return;
    }
    emit(
      state.copyWith(
        currentSurah: event.surah,
        ayats: ayats,
        currentAyatIndex: idx,
      ),
    );
    if (isSameAyat && _loaded) {
      await _resume(emit);
    } else {
      await _playCurrent(emit);
    }
  }

  Future<void> _resume(Emitter<AudioPlayerState> emit) async {
    try {
      await _player.resume();
      emit(state.copyWith(isPlaying: true));
    } catch (_) {
      await _playCurrent(emit);
    }
  }

  Future<void> _onTogglePlayPause(
    TogglePlayPauseEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state.isPlaying) {
      await _pause(emit);
    } else if (_loaded) {
      await _resume(emit);
    } else {
      await _playCurrent(emit);
    }
  }

  Future<void> _goTo(int index, Emitter<AudioPlayerState> emit) async {
    final wasPlaying = state.isPlaying;
    _loaded = false;
    emit(
      state.copyWith(
        currentAyatIndex: index,
        positionSeconds: 0,
        clearDuration: true,
        memCurrentRepeat: 1,
      ),
    );
    if (wasPlaying) {
      await _playCurrent(emit);
    } else {
      _token++;
      try {
        await _player.stop();
      } catch (_) {}
    }
  }

  Future<void> _onNext(
    NextAyatEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state.ayats.isEmpty) return;
    final next = state.currentAyatIndex + 1;
    if (next < state.ayats.length) {
      await _goTo(next, emit);
    } else if (state.mode == PlaybackMode.fullSurah) {
      await _goTo(0, emit);
    } else {
      await _stopAtEnd(emit);
    }
  }

  Future<void> _onPrevious(
    PreviousAyatEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state.ayats.isEmpty) return;
    // Like most players: restart the Ayat first, go back when near the start.
    if (state.positionSeconds > 3 && _loaded) {
      await _player.seek(Duration.zero);
      emit(state.copyWith(positionSeconds: 0));
      return;
    }
    await _goTo(
      (state.currentAyatIndex - 1).clamp(0, state.ayats.length - 1),
      emit,
    );
  }

  Future<void> _onSeek(
    SeekAudioEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final target = event.seconds.clamp(0, state.currentAyatDuration);
    emit(state.copyWith(positionSeconds: target));
    if (_loaded) {
      try {
        await _player.seek(Duration(seconds: target));
      } catch (_) {}
    }
  }

  void _onPosition(_PositionEvent event, Emitter<AudioPlayerState> emit) {
    if (!state.isPlaying || event.seconds == state.positionSeconds) return;
    emit(state.copyWith(positionSeconds: event.seconds));
  }

  void _onDuration(_DurationEvent event, Emitter<AudioPlayerState> emit) {
    if (event.seconds == state.durationSeconds) return;
    emit(state.copyWith(durationSeconds: event.seconds));
  }

  Future<void> _onChangeSpeed(
    ChangeSpeedEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    emit(state.copyWith(speed: event.speed));
    try {
      await _player.setPlaybackRate(event.speed);
    } catch (_) {}
  }

  void _onChangeMode(
    ChangePlaybackModeEvent event,
    Emitter<AudioPlayerState> emit,
  ) {
    emit(state.copyWith(mode: event.mode, memCurrentRepeat: 1));
  }

  void _onConfigureMemorization(
    ConfigureMemorizationRangeEvent event,
    Emitter<AudioPlayerState> emit,
  ) {
    emit(
      state.copyWith(
        mode: PlaybackMode.memorization,
        memStartAyat: event.startAyat,
        memEndAyat: event.endAyat,
        memRepeatPerAyat: event.repeatPerAyat,
        memCurrentRepeat: 1,
      ),
    );
  }

  Future<void> _onSelectReciter(
    SelectReciterEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final surah = state.currentSurah;
    emit(state.copyWith(selectedReciter: event.reciter));
    if (surah == null) return;
    final wasPlaying = state.isPlaying;
    final ayats = await _repository.fetchSurahAyats(
      surah.id,
      reciterId: event.reciter.id,
    );
    _loaded = false;
    emit(
      state.copyWith(
        ayats: ayats,
        currentAyatIndex: state.currentAyatIndex.clamp(0, ayats.length - 1),
      ),
    );
    if (wasPlaying) {
      await _playCurrent(emit);
    } else {
      try {
        await _player.stop();
      } catch (_) {}
    }
  }

  void _onToggleFavoriteReciter(
    ToggleFavoriteReciterEvent event,
    Emitter<AudioPlayerState> emit,
  ) {
    final updated = state.reciters
        .map(
          (r) => r.id == event.reciterId
              ? r.copyWith(isFavorite: !r.isFavorite)
              : r,
        )
        .toList();
    emit(state.copyWith(reciters: updated));
  }

  void _onSetSleepTimer(
    SetSleepTimerEvent event,
    Emitter<AudioPlayerState> emit,
  ) {
    _sleepTimer?.cancel();
    if (event.minutes == null) {
      emit(state.copyWith(clearSleepTimer: true));
      return;
    }
    emit(state.copyWith(sleepTimerMinutes: event.minutes));
    _sleepTimer = Timer(Duration(minutes: event.minutes!), () {
      if (!isClosed && state.isPlaying) {
        add(const TogglePlayPauseEvent());
        add(const SetSleepTimerEvent(null));
      }
    });
  }

  /// An Ayat finished playing: decide what comes next from the mode.
  Future<void> _onComplete(
    _CompleteEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (!state.isPlaying || state.ayats.isEmpty) return;
    switch (state.mode) {
      case PlaybackMode.individualAyat:
        await _stopAtEnd(emit);
      case PlaybackMode.repeatAyat:
        await _playCurrent(emit);
      case PlaybackMode.memorization:
        if (state.memCurrentRepeat < state.memRepeatPerAyat) {
          emit(state.copyWith(memCurrentRepeat: state.memCurrentRepeat + 1));
          await _playCurrent(emit);
        } else {
          final currentNum = state.currentAyat?.ayatNumber ?? 1;
          if (currentNum < state.memEndAyat &&
              state.currentAyatIndex + 1 < state.ayats.length) {
            emit(
              state.copyWith(
                currentAyatIndex: state.currentAyatIndex + 1,
                memCurrentRepeat: 1,
              ),
            );
          } else {
            emit(
              state.copyWith(
                currentAyatIndex: (state.memStartAyat - 1).clamp(
                  0,
                  state.ayats.length - 1,
                ),
                memCurrentRepeat: 1,
              ),
            );
          }
          await _playCurrent(emit);
        }
      case PlaybackMode.sequentialAyat:
      case PlaybackMode.fullSurah:
        final next = state.currentAyatIndex + 1;
        if (next < state.ayats.length) {
          emit(state.copyWith(currentAyatIndex: next, memCurrentRepeat: 1));
          await _playCurrent(emit);
        } else if (state.mode == PlaybackMode.fullSurah) {
          emit(state.copyWith(currentAyatIndex: 0));
          await _playCurrent(emit);
        } else {
          await _stopAtEnd(emit);
        }
    }
  }

  @override
  Future<void> close() async {
    _sleepTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    await _player.dispose();
    return super.close();
  }
}
