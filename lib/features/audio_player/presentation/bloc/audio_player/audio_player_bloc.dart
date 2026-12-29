import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../quran/domain/entities/ayat_entity.dart';
import '../../../../quran/domain/entities/reciter_entity.dart';
import '../../../../quran/domain/entities/surah_entity.dart';
import '../../../../quran/domain/usecases/get_surah_ayats.dart';
import '../../../../quran/domain/usecases/get_surahs.dart';
import '../../../domain/engine/audio_playback_engine.dart';
import '../../../domain/entities/playback_mode.dart';
import '../../../domain/entities/player_preferences.dart';
import '../../../domain/usecases/load_initial_playback.dart';
import '../../../domain/usecases/resolve_playback_source.dart';
import '../../../domain/usecases/save_player_preferences.dart';

export '../../../domain/entities/playback_mode.dart';

part 'audio_player_event.dart';
part 'audio_player_state.dart';

/// Real playback through [AudioPlaybackEngine]: each Ayat is a separate audio
/// file, streamed from the API or read from disk when downloaded.
class AudioPlayerBloc extends Bloc<AudioPlayerEvent, AudioPlayerState> {
  AudioPlayerBloc({
    required this._engine,
    required this._loadInitialPlayback,
    required this._getSurahs,
    required this._getSurahAyats,
    required this._resolveSource,
    required this._savePreferences,
  }) : super(const AudioPlayerState()) {
    on<InitAudioPlayerEvent>(_onInit);
    on<PlaySurahEvent>(_onPlaySurah);
    on<PlayAyatEvent>(_onPlayAyat);
    on<TogglePlayPauseEvent>(_onTogglePlayPause);
    on<NextAyatEvent>(_onNext);
    on<DismissPlayerEvent>(_onDismiss);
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

    // Throttle at the source: the engine ticks several times a second, but
    // the UI only shows whole seconds, so only a changed second becomes an
    // event (and therefore a state).
    _subs.add(
      _engine.positionStream.listen((d) {
        final seconds = d.inSeconds;
        if (isClosed || seconds == _lastTickSecond) return;
        _lastTickSecond = seconds;
        add(_PositionEvent(seconds));
      }),
    );
    _subs.add(
      _engine.durationStream.listen((d) {
        if (!isClosed && d.inSeconds > 0) add(_DurationEvent(d.inSeconds));
      }),
    );
    _subs.add(
      _engine.completionStream.listen((_) {
        if (!isClosed) add(const _CompleteEvent());
      }),
    );
  }

  final AudioPlaybackEngine _engine;
  final LoadInitialPlayback _loadInitialPlayback;
  final GetSurahs _getSurahs;
  final GetSurahAyats _getSurahAyats;
  final ResolvePlaybackSource _resolveSource;
  final SavePlayerPreferences _savePreferences;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _sleepTimer;
  int? _sleepTimerEndEpochMs;
  int _lastTickSecond = -1;

  /// Sleep timer set to "End of current Surah".
  bool _sleepAtSurahEnd = false;
  int _pendingRestorePosition = 0;

  /// True when the engine holds the current Ayat and can simply resume.
  bool _loaded = false;

  /// Guards against stale async work when the user skips quickly.
  int _token = 0;

  static const _genericPlayError =
      'Could not play audio. Check your connection.';

  String get _reciterId => state.selectedReciter?.id ?? '1';

  Future<void> _onInit(
    InitAudioPlayerEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final result = await _loadInitialPlayback(const NoParams());
    result.fold((failure) => emit(state.copyWith(error: failure.message)), (
      initial,
    ) {
      _pendingRestorePosition = initial.positionSeconds;
      emit(
        state.copyWith(
          currentSurah: initial.surah,
          ayats: initial.ayats,
          currentAyatIndex: initial.ayatIndex,
          reciters: initial.reciters,
          selectedReciter: initial.reciter,
          speed: initial.speed,
          mode: initial.mode,
          memStartAyat: initial.memStartAyat,
          memEndAyat: initial.memEndAyat,
          memRepeatPerAyat: initial.memRepeatPerAyat,
          positionSeconds: initial.positionSeconds,
        ),
      );
      _safe(() => _engine.setSpeed(initial.speed));
      if (initial.sleepTimerMinutes != null) {
        add(SetSleepTimerEvent(initial.sleepTimerMinutes));
      }
    });
  }

  /// Runs an engine call whose failure must not break the flow.
  Future<void> _safe(Future<void> Function() call) async {
    try {
      await call();
    } catch (_) {}
  }

  void _persist() {
    final surah = state.currentSurah;
    unawaited(
      _savePreferences(
        PlayerPreferences(
          reciterId: state.selectedReciter?.id,
          speed: state.speed,
          surahId: surah?.id,
          ayatNumber: state.currentAyat?.ayatNumber ?? 1,
          mode: state.mode,
          memStartAyat: state.memStartAyat,
          memEndAyat: state.memEndAyat,
          memRepeatPerAyat: state.memRepeatPerAyat,
          positionSeconds: state.positionSeconds,
          sleepTimerEndEpochMs: _sleepTimerEndEpochMs,
        ),
      ),
    );
  }

  /// Loads the ayahs of [surahId]; emits the error and returns null on failure.
  Future<List<AyatEntity>?> _loadAyats(
    int surahId,
    String reciterId,
    Emitter<AudioPlayerState> emit,
  ) async {
    final result = await _getSurahAyats(
      GetSurahAyatsParams(surahId, reciterId: reciterId),
    );
    return result.fold((Failure f) {
      emit(state.copyWith(isLoading: false, error: f.message));
      return null;
    }, (ayats) => ayats);
  }

  /// Starts (or restarts) playback of the current Ayat.
  Future<void> _playCurrent(Emitter<AudioPlayerState> emit) async {
    final surah = state.currentSurah;
    final ayat = state.currentAyat;
    if (surah == null || ayat == null) return;
    final token = ++_token;
    _lastTickSecond = -1;
    emit(
      state.copyWith(
        isPlaying: true,
        isActive: true,
        isLoading: true,
        positionSeconds: 0,
        clearDuration: true,
        clearError: true,
      ),
    );
    try {
      final resolved = await _resolveSource(
        ResolvePlaybackSourceParams(reciterId: _reciterId, ayat: ayat),
      );
      if (token != _token) return;
      final s = resolved.fold((f) {
        _fail(emit, f.message);
        return null;
      }, (source) => source);
      if (s == null) return;
      await _engine.stop();
      await _engine.setSpeed(state.speed);
      if (s.isLocalFile) {
        await _engine.playFile(s.location);
      } else {
        await _engine.playUrl(s.location);
      }
      if (token != _token) return;
      _loaded = true;
      final resumePos = _pendingRestorePosition;
      _pendingRestorePosition = 0;
      if (resumePos > 0) {
        await _safe(() => _engine.seek(Duration(seconds: resumePos)));
        emit(state.copyWith(isLoading: false, positionSeconds: resumePos));
      } else {
        emit(state.copyWith(isLoading: false));
      }
      _persist();
    } catch (_) {
      if (token != _token) return;
      _fail(emit, _genericPlayError);
    }
  }

  void _fail(Emitter<AudioPlayerState> emit, String message) {
    _loaded = false;
    emit(
      state.copyWith(
        isPlaying: false,
        isActive: false,
        isLoading: false,
        error: message,
      ),
    );
  }

  Future<void> _pause(Emitter<AudioPlayerState> emit) async {
    _token++;
    await _safe(_engine.pause);
    emit(state.copyWith(isPlaying: false, isLoading: false));
    _persist();
  }

  Future<void> _stopAtEnd(Emitter<AudioPlayerState> emit) async {
    _token++;
    _loaded = false;
    await _safe(_engine.stop);
    emit(
      state.copyWith(
        isPlaying: false,
        isActive: false,
        isLoading: false,
        positionSeconds: 0,
      ),
    );
  }

  Future<void> _onDismiss(
    DismissPlayerEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    _token++;
    _loaded = false;
    // Playing it again from the player page resumes from here.
    _pendingRestorePosition = state.positionSeconds;
    emit(state.copyWith(isPlaying: false, isActive: false, isLoading: false));
    await _safe(_engine.stop);
    _persist();
  }

  Future<void> _onPlaySurah(
    PlaySurahEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final ayats = await _loadAyats(event.surah.id, _reciterId, emit);
    if (ayats == null) return;
    _pendingRestorePosition = 0;
    final idx = (event.startAyatNumber - 1).clamp(0, _maxIndex(ayats));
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
        : await _loadAyats(event.surah.id, _reciterId, emit);
    if (ayats == null) return;
    final idx = (event.ayatNumber - 1).clamp(0, _maxIndex(ayats));
    final isSameAyat = sameSurah && state.currentAyatIndex == idx;
    if (!isSameAyat) _pendingRestorePosition = 0;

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

  static int _maxIndex(List<AyatEntity> ayats) =>
      ayats.isEmpty ? 0 : ayats.length - 1;

  Future<void> _resume(Emitter<AudioPlayerState> emit) async {
    try {
      await _engine.resume();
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

  static const _lastSurahId = 114;

  /// Moves to another Ayat of this Surah and plays it.
  Future<void> _goTo(int index, Emitter<AudioPlayerState> emit) async {
    _loaded = false;
    _pendingRestorePosition = 0;
    emit(
      state.copyWith(
        currentAyatIndex: index,
        positionSeconds: 0,
        clearDuration: true,
        memCurrentRepeat: 1,
      ),
    );
    await _playCurrent(emit);
  }

  /// Plays the first (or [fromEnd], the last) Ayat of another Surah.
  Future<void> _goToSurah(
    int surahId,
    Emitter<AudioPlayerState> emit, {
    bool fromEnd = false,
  }) async {
    final token = ++_token;
    _loaded = false;
    _pendingRestorePosition = 0;
    // isPlaying stays true so that a tap on pause cancels the move.
    emit(state.copyWith(isPlaying: true, isLoading: true, clearError: true));
    await _safe(_engine.stop);
    final surahs = (await _getSurahs(const NoParams()))
        .getOrElse(() => const <SurahEntity>[]);
    if (token != _token) return;
    final surah = surahs.where((s) => s.id == surahId).firstOrNull;
    if (surah == null) {
      _fail(emit, _genericPlayError);
      return;
    }
    final result = await _getSurahAyats(
      GetSurahAyatsParams(surah.id, reciterId: _reciterId),
    );
    if (token != _token) return;
    final ayats = result.fold((f) {
      _fail(emit, f.message);
      return null;
    }, (ayats) => ayats);
    if (ayats == null) return;
    emit(
      state.copyWith(
        currentSurah: surah,
        ayats: ayats,
        currentAyatIndex: fromEnd ? _maxIndex(ayats) : 0,
        positionSeconds: 0,
        clearDuration: true,
        memCurrentRepeat: 1,
      ),
    );
    await _playCurrent(emit);
  }

  /// The Ayat after the current one, continuing into the next Surah.
  Future<void> _forward(Emitter<AudioPlayerState> emit) async {
    final surah = state.currentSurah;
    if (surah == null || state.ayats.isEmpty) return;
    final next = state.currentAyatIndex + 1;
    if (next < state.ayats.length) {
      await _goTo(next, emit);
    } else if (state.mode == PlaybackMode.fullSurah) {
      await _goTo(0, emit);
    } else if (surah.id < _lastSurahId) {
      await _goToSurah(surah.id + 1, emit);
    } else {
      await _stopAtEnd(emit);
    }
  }

  Future<void> _onNext(NextAyatEvent event, Emitter<AudioPlayerState> emit) =>
      _forward(emit);

  Future<void> _onPrevious(
    PreviousAyatEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final surah = state.currentSurah;
    if (surah == null || state.ayats.isEmpty) return;
    if (state.currentAyatIndex > 0) {
      await _goTo(state.currentAyatIndex - 1, emit);
    } else if (state.mode == PlaybackMode.fullSurah) {
      await _goTo(_maxIndex(state.ayats), emit);
    } else if (surah.id > 1) {
      await _goToSurah(surah.id - 1, emit, fromEnd: true);
    } else {
      await _goTo(0, emit);
    }
  }

  Future<void> _onSeek(
    SeekAudioEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final target = event.seconds.clamp(0, state.currentAyatDuration);
    _lastTickSecond = target;
    _pendingRestorePosition = _loaded ? 0 : target;
    emit(state.copyWith(positionSeconds: target));
    if (_loaded) await _safe(() => _engine.seek(Duration(seconds: target)));
    _persist();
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
    _persist();
    await _safe(() => _engine.setSpeed(event.speed));
  }

  void _onChangeMode(
    ChangePlaybackModeEvent event,
    Emitter<AudioPlayerState> emit,
  ) {
    emit(state.copyWith(mode: event.mode, memCurrentRepeat: 1));
    _persist();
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
    _persist();
  }

  Future<void> _onSelectReciter(
    SelectReciterEvent event,
    Emitter<AudioPlayerState> emit,
  ) async {
    final surah = state.currentSurah;
    emit(state.copyWith(selectedReciter: event.reciter));
    _persist();
    if (surah == null) return;
    final wasPlaying = state.isPlaying;
    final ayats = await _loadAyats(surah.id, event.reciter.id, emit);
    if (ayats == null) return;
    _loaded = false;
    emit(
      state.copyWith(
        ayats: ayats,
        currentAyatIndex: state.currentAyatIndex.clamp(0, _maxIndex(ayats)),
      ),
    );
    if (wasPlaying) {
      await _playCurrent(emit);
    } else {
      await _safe(_engine.stop);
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
    _sleepAtSurahEnd = event.atSurahEnd;
    if (event.minutes == null) {
      _sleepTimerEndEpochMs = null;
      emit(state.copyWith(clearSleepTimer: true));
      _persist();
      return;
    }
    // At the Surah's end the minutes are only an estimate for the label.
    if (event.atSurahEnd) {
      _sleepTimerEndEpochMs = null;
      emit(state.copyWith(sleepTimerMinutes: event.minutes));
      _persist();
      return;
    }
    _sleepTimerEndEpochMs =
        DateTime.now().millisecondsSinceEpoch + event.minutes! * 60000;
    emit(state.copyWith(sleepTimerMinutes: event.minutes));
    _persist();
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
        final isLast = state.currentAyatIndex + 1 >= state.ayats.length;
        if (isLast && _sleepAtSurahEnd) {
          add(const SetSleepTimerEvent(null));
          await _stopAtEnd(emit);
        } else {
          await _forward(emit);
        }
    }
  }

  @override
  Future<void> close() async {
    _sleepTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    await _engine.dispose();
    return super.close();
  }
}
