import '../../domain/entities/memorization_entity.dart';

class MemorizationModel extends MemorizationEntity {
  const MemorizationModel({
    required super.id,
    required super.surahId,
    required super.surahName,
    required super.startAyat,
    required super.endAyat,
    required super.status,
    super.repeatCount,
    required super.updatedAt,
  });

  factory MemorizationModel.fromEntity(MemorizationEntity e) =>
      MemorizationModel(
        id: e.id,
        surahId: e.surahId,
        surahName: e.surahName,
        startAyat: e.startAyat,
        endAyat: e.endAyat,
        status: e.status,
        repeatCount: e.repeatCount,
        updatedAt: e.updatedAt,
      );

  factory MemorizationModel.fromJson(Map<String, dynamic> json) =>
      MemorizationModel(
        id: json['id'] as String,
        surahId: json['surahId'] as int,
        surahName: json['surahName'] as String,
        startAyat: json['startAyat'] as int,
        endAyat: json['endAyat'] as int,
        status: MemorizationStatus.values.byName(json['status'] as String),
        repeatCount: json['repeatCount'] as int? ?? 3,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'surahId': surahId,
    'surahName': surahName,
    'startAyat': startAyat,
    'endAyat': endAyat,
    'status': status.name,
    'repeatCount': repeatCount,
    'updatedAt': updatedAt.toIso8601String(),
  };
}
