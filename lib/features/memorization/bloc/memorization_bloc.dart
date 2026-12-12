import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/memorization_model.dart';

sealed class MemorizationEvent extends Equatable {
  const MemorizationEvent();
  @override
  List<Object?> get props => [];
}

class UpdateMemorizationStatusEvent extends MemorizationEvent {
  const UpdateMemorizationStatusEvent(this.id, this.status);
  final String id;
  final MemorizationStatus status;
  @override
  List<Object?> get props => [id, status];
}

class AddMemorizationPlanEvent extends MemorizationEvent {
  const AddMemorizationPlanEvent(this.item);
  final MemorizationModel item;
  @override
  List<Object?> get props => [item];
}

class MemorizationState extends Equatable {
  const MemorizationState({this.items = const []});

  final List<MemorizationModel> items;

  int get memorizedCount =>
      items.where((e) => e.status == MemorizationStatus.memorized).length;

  MemorizationState copyWith({List<MemorizationModel>? items}) =>
      MemorizationState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}

class MemorizationBloc extends Bloc<MemorizationEvent, MemorizationState> {
  MemorizationBloc()
    : super(MemorizationState(items: QuranDummyData.initialMemorization)) {
    on<UpdateMemorizationStatusEvent>(_onUpdateStatus);
    on<AddMemorizationPlanEvent>(_onAddPlan);
  }

  void _onUpdateStatus(
    UpdateMemorizationStatusEvent event,
    Emitter<MemorizationState> emit,
  ) {
    final updated = state.items
        .map(
          (e) => e.id == event.id
              ? e.copyWith(status: event.status, updatedAt: DateTime.now())
              : e,
        )
        .toList();
    emit(state.copyWith(items: updated));
  }

  void _onAddPlan(
    AddMemorizationPlanEvent event,
    Emitter<MemorizationState> emit,
  ) {
    emit(state.copyWith(items: [event.item, ...state.items]));
  }
}
