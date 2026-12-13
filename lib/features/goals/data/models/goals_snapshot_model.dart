import '../../domain/entities/daily_goal_entity.dart';
import '../../domain/entities/goals_snapshot_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';

class GoalsSnapshotModel extends GoalsSnapshotEntity {
  const GoalsSnapshotModel({
    required super.goals,
    required super.readingProgress,
    required super.ayatReadToday,
    required super.listeningMinutesToday,
    required super.streakDays,
  });

  factory GoalsSnapshotModel.fromEntity(GoalsSnapshotEntity e) =>
      GoalsSnapshotModel(
        goals: e.goals,
        readingProgress: e.readingProgress,
        ayatReadToday: e.ayatReadToday,
        listeningMinutesToday: e.listeningMinutesToday,
        streakDays: e.streakDays,
      );

  factory GoalsSnapshotModel.fromJson(Map<String, dynamic> json) {
    final p = json['readingProgress'] as Map<String, dynamic>;
    return GoalsSnapshotModel(
      goals: (json['goals'] as List)
          .map((g) {
            final m = g as Map<String, dynamic>;
            return DailyGoalEntity(
              id: m['id'] as String,
              title: m['title'] as String,
              targetValue: m['targetValue'] as int,
              currentValue: m['currentValue'] as int,
              unit: m['unit'] as String,
              streakDays: m['streakDays'] as int? ?? 7,
            );
          })
          .toList(growable: false),
      readingProgress: ReadingProgressEntity(
        surahId: p['surahId'] as int,
        surahName: p['surahName'] as String,
        ayatNumber: p['ayatNumber'] as int,
        totalAyatInSurah: p['totalAyatInSurah'] as int,
        lastAudioPositionSeconds: p['lastAudioPositionSeconds'] as int? ?? 0,
        reciterName: p['reciterName'] as String? ?? 'Mishary Rashid Alafasy',
      ),
      ayatReadToday: json['ayatReadToday'] as int,
      listeningMinutesToday: json['listeningMinutesToday'] as int,
      streakDays: json['streakDays'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'goals': [
      for (final g in goals)
        {
          'id': g.id,
          'title': g.title,
          'targetValue': g.targetValue,
          'currentValue': g.currentValue,
          'unit': g.unit,
          'streakDays': g.streakDays,
        },
    ],
    'readingProgress': {
      'surahId': readingProgress.surahId,
      'surahName': readingProgress.surahName,
      'ayatNumber': readingProgress.ayatNumber,
      'totalAyatInSurah': readingProgress.totalAyatInSurah,
      'lastAudioPositionSeconds': readingProgress.lastAudioPositionSeconds,
      'reciterName': readingProgress.reciterName,
    },
    'ayatReadToday': ayatReadToday,
    'listeningMinutesToday': listeningMinutesToday,
    'streakDays': streakDays,
  };
}
