import 'package:equatable/equatable.dart';

class HadithCollection extends Equatable {
  const HadithCollection({
    required this.key,
    required this.name,
    this.author,
    this.reliability,
    this.totalHadiths,
  });

  final String key;
  final String name;
  final String? author;
  final String? reliability;
  final int? totalHadiths;

  @override
  List<Object?> get props => [key, name, author, reliability, totalHadiths];
}

class Hadith extends Equatable {
  const Hadith({
    required this.collectionName,
    required this.number,
    this.arabic,
    this.english,
    this.bangla,
    this.banglaSource,
    this.grade,
  });

  final String collectionName;
  final String number;
  final String? arabic;
  final String? english;
  final String? bangla;
  final String? banglaSource;
  final String? grade;

  bool get isMachineTranslated => banglaSource == 'machine';

  @override
  List<Object?> get props => [
    collectionName,
    number,
    arabic,
    english,
    bangla,
    banglaSource,
    grade,
  ];
}

/// One page of a paginated hadith list.
class HadithPageData extends Equatable {
  const HadithPageData({
    required this.items,
    this.total = 0,
    this.hasNext = false,
  });

  final List<Hadith> items;
  final int total;
  final bool hasNext;

  @override
  List<Object?> get props => [items, total, hasNext];
}
