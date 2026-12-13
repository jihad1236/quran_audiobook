import 'package:equatable/equatable.dart';

enum DownloadStatus { notStarted, downloading, paused, completed }

/// One surah downloaded (or being downloaded) for one reciter.
class DownloadItemEntity extends Equatable {
  const DownloadItemEntity({
    required this.id,
    required this.surahId,
    required this.surahName,
    required this.reciterName,
    required this.totalMb,
    this.reciterId = '1',
    this.progress = 0.0,
    this.status = DownloadStatus.notStarted,
  });

  final String id;
  final int surahId;
  final String surahName;
  final String reciterName;
  final String reciterId;
  final double totalMb;
  final double progress;
  final DownloadStatus status;

  DownloadItemEntity copyWith({
    double? progress,
    DownloadStatus? status,
    double? totalMb,
  }) => DownloadItemEntity(
    id: id,
    surahId: surahId,
    surahName: surahName,
    reciterName: reciterName,
    reciterId: reciterId,
    totalMb: totalMb ?? this.totalMb,
    progress: progress ?? this.progress,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [
    id,
    surahId,
    surahName,
    reciterName,
    reciterId,
    totalMb,
    progress,
    status,
  ];
}

/// Stable identifier of a (surah, reciter) download.
String downloadId(int surahId, String reciterId) => '$reciterId:$surahId';
