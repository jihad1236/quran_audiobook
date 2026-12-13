import 'package:equatable/equatable.dart';

class AyatEntity extends Equatable {
  const AyatEntity({
    required this.id,
    required this.surahId,
    required this.ayatNumber,
    required this.arabicText,
    required this.transliteration,
    required this.englishTranslation,
    required this.banglaTranslation,
    this.juzNumber = 1,
    this.pageNumber = 1,
    this.sajdahInfo,
    this.durationSeconds = 8,
    this.tafsirText = '',
    this.tafsirSource = 'Tafsir Ibn Kathir (Abridged)',
    this.audioUrl = '',
  });

  final int id;
  final int surahId;
  final int ayatNumber;
  final String arabicText;
  final String transliteration;
  final String englishTranslation;
  final String banglaTranslation;
  final int juzNumber;
  final int pageNumber;
  final String? sajdahInfo;
  final int durationSeconds;
  final String tafsirText;
  final String tafsirSource;
  final String audioUrl;

  @override
  List<Object?> get props => [
    id,
    surahId,
    ayatNumber,
    arabicText,
    transliteration,
    englishTranslation,
    banglaTranslation,
    juzNumber,
    pageNumber,
    sajdahInfo,
    durationSeconds,
    tafsirText,
    tafsirSource,
    audioUrl,
  ];
}
