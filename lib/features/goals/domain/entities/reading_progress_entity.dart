import 'package:equatable/equatable.dart';

class ReadingProgressEntity extends Equatable {
  const ReadingProgressEntity({
    required this.surahId,
    required this.surahName,
    required this.ayatNumber,
    required this.totalAyatInSurah,
    this.lastAudioPositionSeconds = 0,
    this.reciterName = 'Mishary Rashid Alafasy',
  });

  final int surahId;
  final String surahName;
  final int ayatNumber;
  final int totalAyatInSurah;
  final int lastAudioPositionSeconds;
  final String reciterName;

  double get progress => totalAyatInSurah == 0
      ? 0
      : (ayatNumber / totalAyatInSurah).clamp(0.0, 1.0);

  ReadingProgressEntity copyWith({
    int? surahId,
    String? surahName,
    int? ayatNumber,
    int? totalAyatInSurah,
    int? lastAudioPositionSeconds,
    String? reciterName,
  }) => ReadingProgressEntity(
    surahId: surahId ?? this.surahId,
    surahName: surahName ?? this.surahName,
    ayatNumber: ayatNumber ?? this.ayatNumber,
    totalAyatInSurah: totalAyatInSurah ?? this.totalAyatInSurah,
    lastAudioPositionSeconds:
        lastAudioPositionSeconds ?? this.lastAudioPositionSeconds,
    reciterName: reciterName ?? this.reciterName,
  );

  @override
  List<Object?> get props => [
    surahId,
    surahName,
    ayatNumber,
    totalAyatInSurah,
    lastAudioPositionSeconds,
    reciterName,
  ];
}
