import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/logger.dart';
import '../../domain/entities/daily_goal_entity.dart';
import '../../domain/entities/goals_snapshot_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../../domain/usecases/get_goals.dart';
import '../../domain/usecases/increment_goal.dart';
import '../../domain/usecases/save_goals.dart';
import '../../domain/usecases/update_reading_position.dart';

class GoalsState extends Equatable {
  const GoalsState({
    this.goals = const [],
    this.readingProgress = const ReadingProgressEntity(
      surahId: 1,
      surahName: 'Al-Fatihah',
      ayatNumber: 1,
      totalAyatInSurah: 7,
    ),
    this.ayatReadToday = 0,
    this.listeningMinutesToday = 0,
    this.streakDays = 0,
    this.weeklyListeningMinutes = const {},
    this.lastActiveDate,
    this.listeningRemainderSeconds = 0,
  });

  factory GoalsState.fromSnapshot(GoalsSnapshotEntity s) => GoalsState(
    goals: s.goals,
    readingProgress: s.readingProgress,
    ayatReadToday: s.ayatReadToday,
    listeningMinutesToday: s.listeningMinutesToday,
    streakDays: s.streakDays,
    weeklyListeningMinutes: s.weeklyListeningMinutes,
    lastActiveDate: s.lastActiveDate,
    listeningRemainderSeconds: s.listeningRemainderSeconds,
  );

  final List<DailyGoalEntity> goals;
  final ReadingProgressEntity readingProgress;
  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;
  final Map<String, int> weeklyListeningMinutes;
  final String? lastActiveDate;
  final int listeningRemainderSeconds;

  GoalsSnapshotEntity toSnapshot() => GoalsSnapshotEntity(
    goals: goals,
    readingProgress: readingProgress,
    ayatReadToday: ayatReadToday,
    listeningMinutesToday: listeningMinutesToday,
    streakDays: streakDays,
    weeklyListeningMinutes: weeklyListeningMinutes,
    lastActiveDate: lastActiveDate,
    listeningRemainderSeconds: listeningRemainderSeconds,
  );

  GoalsState copyWith({
    List<DailyGoalEntity>? goals,
    ReadingProgressEntity? readingProgress,
    int? ayatReadToday,
    int? listeningMinutesToday,
    int? streakDays,
    Map<String, int>? weeklyListeningMinutes,
    String? lastActiveDate,
    int? listeningRemainderSeconds,
  }) => GoalsState(
    goals: goals ?? this.goals,
    readingProgress: readingProgress ?? this.readingProgress,
    ayatReadToday: ayatReadToday ?? this.ayatReadToday,
    listeningMinutesToday: listeningMinutesToday ?? this.listeningMinutesToday,
    streakDays: streakDays ?? this.streakDays,
    weeklyListeningMinutes:
        weeklyListeningMinutes ?? this.weeklyListeningMinutes,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    listeningRemainderSeconds:
        listeningRemainderSeconds ?? this.listeningRemainderSeconds,
  );

  @override
  List<Object?> get props => [
    goals,
    readingProgress,
    ayatReadToday,
    listeningMinutesToday,
    streakDays,
    weeklyListeningMinutes,
    lastActiveDate,
    listeningRemainderSeconds,
  ];
}

class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit({
    required GetGoals getGoals,
    required IncrementGoal incrementGoal,
    required UpdateReadingPosition updateReadingPosition,
    required SaveGoals saveGoals,
    DateTime Function()? clock,
  }) : _get = getGoals,
       _increment = incrementGoal,
       _updatePosition = updateReadingPosition,
       _save = saveGoals,
       _clock = clock ?? DateTime.now,
       super(_load(getGoals, (clock ?? DateTime.now)()));

  static GoalsState _load(GetGoals getGoals, DateTime now) => getGoals().fold(
    (_) => const GoalsState(),
    (s) => GoalsState.fromSnapshot(_rolloverIfNeeded(s, now)),
  );

  /// Reads storage again after the account changed.
  void reload() => emit(_load(_get, _clock()));

  final GetGoals _get;
  final IncrementGoal _increment;
  final UpdateReadingPosition _updatePosition;
  final SaveGoals _save;
  final DateTime Function() _clock;

  static String dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static GoalsSnapshotEntity _rolloverIfNeeded(
    GoalsSnapshotEntity s,
    DateTime now,
  ) {
    final last = s.lastActiveDate;
    if (last == null) return s;
    final today = dateKey(now);
    if (last == today) return s;

    final yesterday = dateKey(now.subtract(const Duration(days: 1)));
    final keepStreak = last == yesterday;
    final nextStreak = keepStreak ? s.streakDays : 0;

    return s.copyWith(
      goals: [
        for (final g in s.goals)
          g.copyWith(currentValue: 0, streakDays: nextStreak),
      ],
      ayatReadToday: 0,
      listeningMinutesToday: 0,
      listeningRemainderSeconds: 0,
      streakDays: nextStreak,
      weeklyListeningMinutes: _pruneWeekly(s.weeklyListeningMinutes, now),
    );
  }

  static Map<String, int> _pruneWeekly(
    Map<String, int> map,
    DateTime now,
  ) {
    final cutoff = dateKey(now.subtract(const Duration(days: 13)));
    final pruned = <String, int>{};
    for (final e in map.entries) {
      if (e.key.compareTo(cutoff) >= 0) {
        pruned[e.key] = e.value;
      }
    }
    return Map<String, int>.unmodifiable(pruned);
  }

  GoalsSnapshotEntity _touchActivity(GoalsSnapshotEntity raw) {
    final now = _clock();
    final rolled = _rolloverIfNeeded(raw, now);
    final today = dateKey(now);
    if (rolled.lastActiveDate == today) return rolled;

    final yesterday = dateKey(now.subtract(const Duration(days: 1)));
    final nextStreak = rolled.lastActiveDate == yesterday
        ? rolled.streakDays + 1
        : 1;
    return rolled.copyWith(
      streakDays: nextStreak,
      lastActiveDate: today,
      goals: [
        for (final g in rolled.goals) g.copyWith(streakDays: nextStreak),
      ],
    );
  }

  GoalsSnapshotEntity _bumpGoal(
    GoalsSnapshotEntity s,
    String goalId,
    int delta,
  ) {
    if (delta <= 0) return s;
    return s.copyWith(
      goals: [
        for (final g in s.goals)
          if (g.id == goalId)
            g.copyWith(
              currentValue: (g.currentValue + delta).clamp(0, g.targetValue),
            )
          else
            g,
      ],
    );
  }

  void incrementGoal(String goalId) =>
      _apply(_increment(state.toSnapshot(), goalId));

  void updateReadingPosition({
    required int surahId,
    required String surahName,
    required int ayatNumber,
    required int totalAyatInSurah,
    String? reciterName,
    int? lastAudioPositionSeconds,
  }) {
    final current = _touchActivity(state.toSnapshot());
    var next = _updatePosition(
      UpdateReadingPositionParams(
        current: current,
        surahId: surahId,
        surahName: surahName,
        ayatNumber: ayatNumber,
        totalAyatInSurah: totalAyatInSurah,
      ),
    );
    if (reciterName != null || lastAudioPositionSeconds != null) {
      next = next.copyWith(
        readingProgress: next.readingProgress.copyWith(
          reciterName: reciterName,
          lastAudioPositionSeconds: lastAudioPositionSeconds,
        ),
      );
    }
    next = _bumpGoal(next, 'goal_ayat', 1);
    _apply(next);
  }

  /// Accumulates real playback time (in seconds), rolling every 60 seconds
  /// into `listeningMinutesToday`, `weeklyListeningMinutes[today]`, and the
  /// daily listening goal, and persists everything to local storage.
  void recordListeningSeconds(int seconds) {
    if (seconds <= 0) return;
    final now = _clock();
    final today = dateKey(now);
    final active = _touchActivity(state.toSnapshot());
    final totalSeconds = active.listeningRemainderSeconds + seconds;
    final addedMinutes = totalSeconds ~/ 60;
    final remainder = totalSeconds % 60;

    var next = active.copyWith(listeningRemainderSeconds: remainder);
    if (addedMinutes > 0) {
      final weekly = Map<String, int>.of(
        _pruneWeekly(active.weeklyListeningMinutes, now),
      );
      weekly[today] = (weekly[today] ?? 0) + addedMinutes;
      next = next.copyWith(
        listeningMinutesToday: active.listeningMinutesToday + addedMinutes,
        weeklyListeningMinutes: Map<String, int>.unmodifiable(weekly),
      );
      next = _bumpGoal(next, 'goal_listen', addedMinutes);
    }
    _apply(next);
  }

  /// Logs newly memorized ayats toward the daily memorization goal & streak.
  void recordMemorizedAyats(int count) {
    if (count <= 0) return;
    final active = _touchActivity(state.toSnapshot());
    _apply(_bumpGoal(active, 'goal_memo', count));
  }

  /// Emits immediately, then persists fire-and-forget (failures are logged).
  void _apply(GoalsSnapshotEntity next) {
    emit(GoalsState.fromSnapshot(next));
    unawaited(
      _save(next).then(
        (r) =>
            r.fold((f) => logDebug('goals save failed: ${f.message}'), (_) {}),
      ),
    );
  }
}
