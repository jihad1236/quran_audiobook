import 'package:equatable/equatable.dart';

class SurahDownloadParams extends Equatable {
  const SurahDownloadParams({required this.reciterId, required this.surahId});

  final String reciterId;
  final int surahId;

  @override
  List<Object?> get props => [reciterId, surahId];
}
