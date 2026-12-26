import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/logger.dart';
import '../../../domain/entities/memorization_entity.dart';
import '../../../domain/usecases/add_memorization_plan.dart';
import '../../../domain/usecases/get_memorization_plans.dart';
import '../../../domain/usecases/save_memorization_plans.dart';
import '../../../domain/usecases/update_memorization_status.dart';

part 'memorization_event.dart';
part 'memorization_state.dart';

class MemorizationBloc extends Bloc<MemorizationEvent, MemorizationState> {
  MemorizationBloc({
    required GetMemorizationPlans getPlans,
    required UpdateMemorizationStatus updateStatus,
    required AddMemorizationPlan addPlan,
    required SaveMemorizationPlans savePlans,
  }) : _get = getPlans,
       _update = updateStatus,
       _add = addPlan,
       _save = savePlans,
       super(
         MemorizationState(items: getPlans().fold((_) => const [], (v) => v)),
       ) {
    on<ReloadMemorizationEvent>(
      (_, emit) => emit(
        state.copyWith(items: _get().fold((_) => const [], (v) => v)),
      ),
    );
    on<UpdateMemorizationStatusEvent>(
      (e, emit) => _apply(emit, _update(state.items, e.id, e.status)),
    );
    on<AddMemorizationPlanEvent>(
      (e, emit) => _apply(emit, _add(state.items, e.item)),
    );
  }

  final GetMemorizationPlans _get;
  final UpdateMemorizationStatus _update;
  final AddMemorizationPlan _add;
  final SaveMemorizationPlans _save;

  /// Emits immediately, then persists fire-and-forget (failures are logged).
  void _apply(Emitter<MemorizationState> emit, List<MemorizationEntity> items) {
    emit(state.copyWith(items: items));
    unawaited(
      _save(items).then(
        (r) => r.fold(
          (f) => logDebug('memorization save failed: ${f.message}'),
          (_) {},
        ),
      ),
    );
  }
}
