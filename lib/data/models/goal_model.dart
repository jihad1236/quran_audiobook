import 'package:equatable/equatable.dart';

class DailyGoalModel extends Equatable {
  const DailyGoalModel({
    required this.id,
    required this.title,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    this.streakDays = 7,
  });

  final String id;
  final String title;
  final int targetValue;
  final int currentValue;
  final String unit;
  final int streakDays;

  double get progress =>
      targetValue == 0 ? 0 : (currentValue / targetValue).clamp(0.0, 1.0);

  DailyGoalModel copyWith({int? currentValue, int? targetValue}) =>
      DailyGoalModel(
        id: id,
        title: title,
        targetValue: targetValue ?? this.targetValue,
        currentValue: currentValue ?? this.currentValue,
        unit: unit,
        streakDays: streakDays,
      );

  @override
  List<Object?> get props => [
    id,
    title,
    targetValue,
    currentValue,
    unit,
    streakDays,
  ];
}

class ReadingProgressModel extends Equatable {
  const ReadingProgressModel({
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
