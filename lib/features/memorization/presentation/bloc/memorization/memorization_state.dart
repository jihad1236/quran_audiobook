part of 'memorization_bloc.dart';

class MemorizationState extends Equatable {
  const MemorizationState({this.items = const []});

  final List<MemorizationEntity> items;

  int countOf(MemorizationStatus s) => items.where((e) => e.status == s).length;

  int get memorizedCount => countOf(MemorizationStatus.memorized);

  /// First range that is not yet memorized (the "active plan"), if any.
  MemorizationEntity? get activePlan {
    for (final m in items) {
      if (m.status != MemorizationStatus.memorized) return m;
    }
    return null;
  }

  MemorizationState copyWith({List<MemorizationEntity>? items}) =>
      MemorizationState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}
