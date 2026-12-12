import 'package:equatable/equatable.dart';

enum RevelationType { makki, madani }

class SurahModel extends Equatable {
  const SurahModel({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameBangla,
    required this.revelationType,
    required this.totalAyat,
    this.description = '',
    this.isFeatured = false,
  });

  final int id;
  final String nameArabic;
  final String nameEnglish;
  final String nameBangla;
  final RevelationType revelationType;
  final int totalAyat;
  final String description;
  final bool isFeatured;

  String get revelationLabel =>
      revelationType == RevelationType.makki ? 'Makki' : 'Madani';

  factory SurahModel.fromJson(Map<String, dynamic> json) => SurahModel(
    id: json['id'] as int,
    nameArabic: json['nameArabic'] as String,
    nameEnglish: json['nameEnglish'] as String,
    nameBangla: json['nameBangla'] as String,
    revelationType: (json['revelationType'] as String) == 'Madani'
        ? RevelationType.madani
        : RevelationType.makki,
    totalAyat: json['totalAyat'] as int,
    description: (json['description'] as String?) ?? '',
    isFeatured: (json['isFeatured'] as bool?) ?? false,
  );

  @override
  List<Object?> get props => [
    id,
    nameArabic,
    nameEnglish,
    nameBangla,
    revelationType,
    totalAyat,
    description,
    isFeatured,
  ];
}
