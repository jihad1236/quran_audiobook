import 'package:equatable/equatable.dart';

/// Progress report of a running surah download. When [totalBytes] is not null
/// the whole surah has been saved.
class DownloadProgressEntity extends Equatable {
  const DownloadProgressEntity(this.progress, {this.totalBytes});

  final double progress;
  final int? totalBytes;

  bool get isDone => totalBytes != null;

  @override
  List<Object?> get props => [progress, totalBytes];
}
