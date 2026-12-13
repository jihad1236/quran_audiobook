import 'package:equatable/equatable.dart';

enum RevelationType { makki, madani }

class SurahEntity extends Equatable {
  const SurahEntity({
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
