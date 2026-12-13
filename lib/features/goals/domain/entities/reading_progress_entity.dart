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
