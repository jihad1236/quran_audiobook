import 'package:equatable/equatable.dart';

/// One word of an ayah with transliteration and meaning.
class WordEntity extends Equatable {
  const WordEntity({
    required this.arabic,
    required this.transliteration,
    required this.translation,
  });

  final String arabic;
  final String transliteration;
  final String translation;

  @override
  List<Object?> get props => [arabic, transliteration, translation];
}
