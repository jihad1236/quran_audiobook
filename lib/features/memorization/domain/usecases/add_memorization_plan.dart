import '../entities/memorization_entity.dart';

class AddMemorizationPlan {
  const AddMemorizationPlan();

  List<MemorizationEntity> call(
    List<MemorizationEntity> current,
    MemorizationEntity item,
  ) => [item, ...current];
}
