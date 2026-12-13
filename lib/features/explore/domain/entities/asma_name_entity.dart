import 'package:equatable/equatable.dart';

/// One of the 99 Names of Allah.
class AsmaName extends Equatable {
  const AsmaName({
    required this.number,
    required this.arabic,
    required this.transliteration,
    this.english,
    this.meaning,
  });

  final String number;
  final String arabic;
  final String transliteration;
  final String? english;
  final String? meaning;

  @override
  List<Object?> get props => [
    number,
    arabic,
    transliteration,
    english,
    meaning,
  ];
}
