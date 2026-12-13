import 'package:equatable/equatable.dart';

/// Commentary text for one ayah from one tafsir source.
class TafsirEntity extends Equatable {
  const TafsirEntity({required this.sourceKey, required this.text});

  final String sourceKey;
  final String text;

  bool get isEmpty => text.isEmpty;

  @override
  List<Object?> get props => [sourceKey, text];
}
