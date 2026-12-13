import 'package:equatable/equatable.dart';

/// Identifies one ayah (surah number + ayah number).
class AyahRefParams extends Equatable {
  const AyahRefParams(this.surahId, this.ayah);

  final int surahId;
  final int ayah;

  @override
  List<Object?> get props => [surahId, ayah];
}
