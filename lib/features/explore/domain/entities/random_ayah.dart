import 'package:equatable/equatable.dart';

/// The "Ayah of the moment" shown on the Explore hub.
class RandomAyah extends Equatable {
  const RandomAyah({
    required this.arabic,
    required this.translation,
    required this.surahName,
    required this.verseKey,
  });

  final String arabic;
  final String translation;
  final String surahName;
  final String verseKey;

  @override
  List<Object?> get props => [arabic, translation, surahName, verseKey];
}
