import 'package:equatable/equatable.dart';

class ReciterModel extends Equatable {
  const ReciterModel({
    required this.id,
    required this.name,
    required this.style,
    required this.description,
    this.audioFormat = 'MP3 192kbps • Ayat-by-Ayat',
    this.supportedSurahsCount = 114,
    this.isFavorite = false,
  });

  factory ReciterModel.fromApi(Map<String, dynamic> j) => ReciterModel(
    id: '${j['id']}',
    name: j['name'] as String,
    style: (j['style'] as String?) ?? 'Murattal',
    description: (j['name_arabic'] as String?) ?? '',
    audioFormat: 'MP3 • Ayat-by-Ayat',
  );

  final String id;
  final String name;
  final String style;
  final String description;
  final String audioFormat;
  final int supportedSurahsCount;
  final bool isFavorite;

  ReciterModel copyWith({bool? isFavorite}) => ReciterModel(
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
