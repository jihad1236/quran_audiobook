import 'package:equatable/equatable.dart';

/// What the player remembers between launches.
class PlayerPreferences extends Equatable {
  const PlayerPreferences({
    this.reciterId,
    this.speed = 1.0,
    this.surahId,
    this.ayatNumber = 1,
  });

  final String? reciterId;
  final double speed;
  final int? surahId;
  final int ayatNumber;

  @override
  List<Object?> get props => [reciterId, speed, surahId, ayatNumber];
}
