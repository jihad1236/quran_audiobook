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
    this.weeklyListeningMinutes = const {},
    this.lastActiveDate,
    this.listeningRemainderSeconds = 0,
  });

  final List<DailyGoalEntity> goals;
  final ReadingProgressEntity readingProgress;
  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;

  /// Persisted daily listening totals keyed by ISO date (`YYYY-MM-DD`).
  final Map<String, int> weeklyListeningMinutes;

  /// Last calendar day (`YYYY-MM-DD`) the user logged activity.
  final String? lastActiveDate;

  /// Sub-minute listening seconds carried across sessions until a full minute
  /// is reached.
  final int listeningRemainderSeconds;

  GoalsSnapshotEntity copyWith({
    List<DailyGoalEntity>? goals,
    ReadingProgressEntity? readingProgress,
    int? ayatReadToday,
    int? listeningMinutesToday,
    int? streakDays,
    Map<String, int>? weeklyListeningMinutes,
    String? lastActiveDate,
    int? listeningRemainderSeconds,
  }) => GoalsSnapshotEntity(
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
