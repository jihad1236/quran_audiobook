import '../entities/memorization_entity.dart';

class UpdateMemorizationStatus {
  const UpdateMemorizationStatus({this.clock = DateTime.now});

  final DateTime Function() clock;

  List<MemorizationEntity> call(
    List<MemorizationEntity> current,
    String id,
    MemorizationStatus status,
  ) => current
      .map(
        (e) => e.id == id ? e.copyWith(status: status, updatedAt: clock()) : e,
      )
      .toList();
}
