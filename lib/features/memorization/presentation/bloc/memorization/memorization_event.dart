part of 'memorization_bloc.dart';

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
  final MemorizationEntity item;
  @override
  List<Object?> get props => [item];
}

/// Reads storage again after the account changed.
class ReloadMemorizationEvent extends MemorizationEvent {
  const ReloadMemorizationEvent();
}
