import 'package:equatable/equatable.dart';

class ReciterEntity extends Equatable {
  const ReciterEntity({
    required this.id,
    required this.name,
    required this.style,
    required this.description,
    this.audioFormat = 'MP3 192kbps • Ayat-by-Ayat',
    this.supportedSurahsCount = 114,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String style;
  final String description;
  final String audioFormat;
  final int supportedSurahsCount;
  final bool isFavorite;

  ReciterEntity copyWith({bool? isFavorite}) => ReciterEntity(
    id: id,
    name: name,
    style: style,
    description: description,
    audioFormat: audioFormat,
    supportedSurahsCount: supportedSurahsCount,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    style,
    description,
    audioFormat,
    supportedSurahsCount,
    isFavorite,
  ];
}
