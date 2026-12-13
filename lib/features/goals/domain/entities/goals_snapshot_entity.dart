import 'package:equatable/equatable.dart';

import 'daily_goal_entity.dart';
import 'reading_progress_entity.dart';

/// Everything the goals feature persists as one document.
class GoalsSnapshotEntity extends Equatable {
  const GoalsSnapshotEntity({
    required this.goals,
    required this.readingProgress,
    required this.ayatReadToday,
    required this.listeningMinutesToday,
    required this.streakDays,
  });

  final List<DailyGoalEntity> goals;
  final ReadingProgressEntity readingProgress;
  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;

  GoalsSnapshotEntity copyWith({
    List<DailyGoalEntity>? goals,
    ReadingProgressEntity? readingProgress,
    int? ayatReadToday,
    int? listeningMinutesToday,
    int? streakDays,
  }) => GoalsSnapshotEntity(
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
