import 'package:equatable/equatable.dart';

class HadithCollection extends Equatable {
  const HadithCollection({required this.key, required this.name});

  final String key;
  final String name;

  @override
  List<Object?> get props => [key, name];
}

class Hadith extends Equatable {
  const Hadith({
    required this.collectionName,
    required this.number,
    this.arabic,
    this.english,
    this.grade,
  });

  final String collectionName;
  final String number;
  final String? arabic;
  final String? english;
  final String? grade;

  @override
  List<Object?> get props => [collectionName, number, arabic, english, grade];
}
