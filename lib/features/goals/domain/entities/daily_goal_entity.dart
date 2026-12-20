import 'package:equatable/equatable.dart';

class DailyGoalEntity extends Equatable {
  const DailyGoalEntity({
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

  DailyGoalEntity copyWith({
    int? currentValue,
    int? targetValue,
    int? streakDays,
  }) => DailyGoalEntity(
    id: id,
    title: title,
    targetValue: targetValue ?? this.targetValue,
    currentValue: currentValue ?? this.currentValue,
    unit: unit,
    streakDays: streakDays ?? this.streakDays,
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
