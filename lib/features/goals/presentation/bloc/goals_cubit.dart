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
  });

  factory GoalsState.fromSnapshot(GoalsSnapshotEntity s) => GoalsState(
    goals: s.goals,
    readingProgress: s.readingProgress,
    ayatReadToday: s.ayatReadToday,
    listeningMinutesToday: s.listeningMinutesToday,
    streakDays: s.streakDays,
  );

  final List<DailyGoalEntity> goals;
  final ReadingProgressEntity readingProgress;
  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;

  GoalsSnapshotEntity toSnapshot() => GoalsSnapshotEntity(
    goals: goals,
    readingProgress: readingProgress,
    ayatReadToday: ayatReadToday,
    listeningMinutesToday: listeningMinutesToday,
    streakDays: streakDays,
  );

  GoalsState copyWith({
    List<DailyGoalEntity>? goals,
    ReadingProgressEntity? readingProgress,
    int? ayatReadToday,
    int? listeningMinutesToday,
    int? streakDays,
  }) => GoalsState(
    goals: goals ?? this.goals,
    readingProgress: readingProgress ?? this.readingProgress,
    ayatReadToday: ayatReadToday ?? this.ayatReadToday,
    listeningMinutesToday: listeningMinutesToday ?? this.listeningMinutesToday,
    streakDays: streakDays ?? this.streakDays,
  );

  @override
  List<Object?> get props => [
    goals,
    readingProgress,
    ayatReadToday,
    listeningMinutesToday,
    streakDays,
  ];
}

class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit({
    required GetGoals getGoals,
    required IncrementGoal incrementGoal,
    required UpdateReadingPosition updateReadingPosition,
    required SaveGoals saveGoals,
  }) : _increment = incrementGoal,
       _updatePosition = updateReadingPosition,
       _save = saveGoals,
       super(
         getGoals().fold((_) => const GoalsState(), GoalsState.fromSnapshot),
       );

  final IncrementGoal _increment;
  final UpdateReadingPosition _updatePosition;
  final SaveGoals _save;

  void incrementGoal(String goalId) =>
      _apply(_increment(state.toSnapshot(), goalId));

  void updateReadingPosition({
    required int surahId,
    required String surahName,
    required int ayatNumber,
    required int totalAyatInSurah,
  }) => _apply(
    _updatePosition(
      UpdateReadingPositionParams(
        current: state.toSnapshot(),
        surahId: surahId,
        surahName: surahName,
        ayatNumber: ayatNumber,
        totalAyatInSurah: totalAyatInSurah,
      ),
    ),
  );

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
