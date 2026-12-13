import '../entities/goals_snapshot_entity.dart';
import '../entities/reading_progress_entity.dart';

class UpdateReadingPositionParams {
  const UpdateReadingPositionParams({
    required this.current,
    required this.surahId,
    required this.surahName,
    required this.ayatNumber,
    required this.totalAyatInSurah,
  });

  final GoalsSnapshotEntity current;
  final int surahId;
  final String surahName;
  final int ayatNumber;
  final int totalAyatInSurah;
}

/// Moves the reading bookmark and counts one more ayat read today.
class UpdateReadingPosition {
  const UpdateReadingPosition();

  GoalsSnapshotEntity call(UpdateReadingPositionParams p) => p.current.copyWith(
    readingProgress: ReadingProgressEntity(
      surahId: p.surahId,
      surahName: p.surahName,
      ayatNumber: p.ayatNumber,
      totalAyatInSurah: p.totalAyatInSurah,
      reciterName: p.current.readingProgress.reciterName,
    ),
    ayatReadToday: p.current.ayatReadToday + 1,
  );
}
