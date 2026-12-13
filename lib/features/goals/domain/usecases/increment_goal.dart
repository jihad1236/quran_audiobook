import '../entities/goals_snapshot_entity.dart';

class IncrementGoal {
  const IncrementGoal();

  GoalsSnapshotEntity call(GoalsSnapshotEntity current, String goalId) =>
      current.copyWith(
        goals: current.goals.map((g) {
          if (g.id != goalId) return g;
          return g.copyWith(
            currentValue: (g.currentValue + 1).clamp(0, g.targetValue),
          );
        }).toList(),
      );
}
