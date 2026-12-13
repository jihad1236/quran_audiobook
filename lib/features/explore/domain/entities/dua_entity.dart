import 'package:equatable/equatable.dart';

class DuaCategory extends Equatable {
  const DuaCategory({
    required this.id,
    required this.name,
    required this.count,
  });

  final String id;
  final String name;
  final int count;

  @override
  List<Object?> get props => [id, name, count];
}

class Dua extends Equatable {
  const Dua({
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.source,
  });

  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String? source;

  @override
  List<Object?> get props => [
    title,
    arabic,
    transliteration,
    translation,
    source,
  ];
}
