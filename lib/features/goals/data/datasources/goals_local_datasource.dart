import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/daily_goal_entity.dart';
import '../../domain/entities/goals_snapshot_entity.dart';
import '../../domain/entities/reading_progress_entity.dart';
import '../models/goals_snapshot_model.dart';

abstract interface class GoalsLocalDataSource {
  /// Saved goals, or the first-launch defaults when nothing is saved.
  /// Throws [CacheException] when the saved document is unreadable.
  GoalsSnapshotModel read();

  Future<void> write(GoalsSnapshotEntity snapshot);
}

class GoalsLocalDataSourceImpl implements GoalsLocalDataSource {
  const GoalsLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  GoalsSnapshotModel read() {
    final raw = _storage.getString(StorageKeys.goals);
    if (raw == null) return defaultGoals;
    try {
      return GoalsSnapshotModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      throw const CacheException('Could not read saved goals');
    }
  }

  @override
  Future<void> write(GoalsSnapshotEntity snapshot) => _storage.setString(
    StorageKeys.goals,
    jsonEncode(GoalsSnapshotModel.fromEntity(snapshot).toJson()),
  );

  /// First-launch content: targets only, no progress yet.
  static const GoalsSnapshotModel defaultGoals = GoalsSnapshotModel(
    goals: [
      DailyGoalEntity(
        id: 'goal_ayat',
        title: 'Read 15 Ayat Daily',
        targetValue: 15,
        currentValue: 0,
        unit: 'Ayat',
        streakDays: 0,
      ),
      DailyGoalEntity(
        id: 'goal_listen',
        title: 'Listen 20 Minutes',
        targetValue: 20,
        currentValue: 0,
        unit: 'min',
        streakDays: 0,
      ),
      DailyGoalEntity(
        id: 'goal_memo',
        title: 'Memorize 5 Ayat',
        targetValue: 5,
        currentValue: 0,
        unit: 'Ayat',
        streakDays: 0,
      ),
    ],
    readingProgress: ReadingProgressEntity(
      surahId: 1,
      surahName: 'Al-Fatihah',
      ayatNumber: 1,
      totalAyatInSurah: 7,
      lastAudioPositionSeconds: 0,
      reciterName: 'Mishary Rashid Alafasy',
    ),
    ayatReadToday: 0,
    listeningMinutesToday: 0,
    streakDays: 0,
  );
}
