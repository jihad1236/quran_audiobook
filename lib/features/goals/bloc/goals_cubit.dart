import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/goal_model.dart';

class GoalsState extends Equatable {
  const GoalsState({
    this.goals = const [],
    this.readingProgress = QuranDummyData.initialProgress,
    this.ayatReadToday = 11,
    this.listeningMinutesToday = 14,
    this.streakDays = 9,
  });

  final List<DailyGoalModel> goals;
  final ReadingProgressModel readingProgress;
  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;

  GoalsState copyWith({
    List<DailyGoalModel>? goals,
    ReadingProgressModel? readingProgress,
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
  GoalsCubit() : super(const GoalsState(goals: QuranDummyData.initialGoals));

  void incrementGoal(String goalId) {
    final updated = state.goals.map((g) {
      if (g.id != goalId) return g;
      return g.copyWith(
        currentValue: (g.currentValue + 1).clamp(0, g.targetValue),
      );
    }).toList();
    emit(state.copyWith(goals: updated));
  }

  void updateReadingPosition({
    required int surahId,
    required String surahName,
    required int ayatNumber,
    required int totalAyatInSurah,
  }) {
    emit(
      state.copyWith(
        readingProgress: ReadingProgressModel(
          surahId: surahId,
          surahName: surahName,
          ayatNumber: ayatNumber,
          totalAyatInSurah: totalAyatInSurah,
          reciterName: state.readingProgress.reciterName,
        ),
        ayatReadToday: state.ayatReadToday + 1,
      ),
    );
  }
}
