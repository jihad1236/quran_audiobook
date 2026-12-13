import 'package:equatable/equatable.dart';

/// A mutashabihat (similar wording) verse reference.
class SimilarVerseEntity extends Equatable {
  const SimilarVerseEntity({
    required this.verseKey,
    required this.arabic,
    required this.translation,
  });

  final String verseKey;
  final String arabic;
  final String translation;

  @override
  List<Object?> get props => [verseKey, arabic, translation];
}
