part of 'audio_player_bloc.dart';

class AudioPlayerState extends Equatable {
  const AudioPlayerState({
    this.currentSurah,
    this.ayats = const [],
    this.currentAyatIndex = 0,
    this.isPlaying = false,
    this.isActive = false,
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

  final SurahEntity? currentSurah;
  final List<AyatEntity> ayats;
  final int currentAyatIndex;
  final bool isPlaying;

  /// The user is listening (playing or paused), as opposed to a track that was
  /// only restored, finished or dismissed.
  final bool isActive;
  final bool isLoading;
  final String? error;
  final int positionSeconds;

  /// Real duration reported by the audio engine (null until known).
  final int? durationSeconds;
  final double speed;
  final PlaybackMode mode;
  final List<ReciterEntity> reciters;
  final ReciterEntity? selectedReciter;
  final int? sleepTimerMinutes;
  final int memStartAyat;
  final int memEndAyat;
  final int memRepeatPerAyat;
  final int memCurrentRepeat;

  AyatEntity? get currentAyat =>
      ayats.isNotEmpty && currentAyatIndex < ayats.length
      ? ayats[currentAyatIndex]
      : null;

  int get currentAyatDuration {
    final d = durationSeconds ?? currentAyat?.durationSeconds ?? 6;
    return d <= 0 ? 1 : d;
  }

  /// Whether playback carries on to the next Ayat by itself.
  bool get autoPlay =>
      mode == PlaybackMode.sequentialAyat || mode == PlaybackMode.fullSurah;

  double get progress =>
      (positionSeconds / currentAyatDuration).clamp(0.0, 1.0);

  AudioPlayerState copyWith({
    SurahEntity? currentSurah,
    List<AyatEntity>? ayats,
    int? currentAyatIndex,
    bool? isPlaying,
    bool? isActive,
    bool? isLoading,
    String? error,
    bool clearError = false,
    int? positionSeconds,
    int? durationSeconds,
    bool clearDuration = false,
    double? speed,
    PlaybackMode? mode,
    List<ReciterEntity>? reciters,
    ReciterEntity? selectedReciter,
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
    isActive: isActive ?? this.isActive,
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
    isActive,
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
