import 'package:equatable/equatable.dart';

enum MemorizationStatus { notStarted, learning, practicing, memorized }

extension MemorizationStatusLabel on MemorizationStatus {
  String get label => switch (this) {
    MemorizationStatus.notStarted => 'Not Started',
    MemorizationStatus.learning => 'Learning',
    MemorizationStatus.practicing => 'Practicing',
    MemorizationStatus.memorized => 'Memorized',
  };
}

class MemorizationEntity extends Equatable {
  const MemorizationEntity({
    required this.id,
    required this.surahId,
    required this.surahName,
    required this.startAyat,
    required this.endAyat,
    required this.status,
    this.repeatCount = 3,
    required this.updatedAt,
  });

  final String id;
  final int surahId;
  final String surahName;
  final int startAyat;
  final int endAyat;
  final MemorizationStatus status;
  final int repeatCount;
  final DateTime updatedAt;

  String get statusLabel => status.label;

  MemorizationEntity copyWith({
    MemorizationStatus? status,
    int? repeatCount,
    DateTime? updatedAt,
  }) => MemorizationEntity(
    id: id,
    surahId: surahId,
    surahName: surahName,
    startAyat: startAyat,
    endAyat: endAyat,
    status: status ?? this.status,
    repeatCount: repeatCount ?? this.repeatCount,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    surahId,
    surahName,
    startAyat,
    endAyat,
    status,
    repeatCount,
    updatedAt,
  ];
}
