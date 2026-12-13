part of 'downloads_bloc.dart';

sealed class DownloadsEvent extends Equatable {
  const DownloadsEvent();
  @override
  List<Object?> get props => [];
}

class LoadDownloadsEvent extends DownloadsEvent {
  const LoadDownloadsEvent();
}

/// Download every Ayat audio file of a Surah for one reciter.
class StartDownloadEvent extends DownloadsEvent {
  const StartDownloadEvent(this.surah, this.reciter);
  final SurahEntity surah;
  final ReciterEntity reciter;
  @override
  List<Object?> get props => [surah.id, reciter.id];
}

class ResumeDownloadEvent extends DownloadsEvent {
  const ResumeDownloadEvent(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class PauseDownloadEvent extends DownloadsEvent {
  const PauseDownloadEvent(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class DeleteDownloadEvent extends DownloadsEvent {
  const DeleteDownloadEvent(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class _ProgressEvent extends DownloadsEvent {
  const _ProgressEvent(this.id, this.progress);
  final String id;
  final double progress;
  @override
  List<Object?> get props => [id, progress];
}

/// Terminal event of a run. [DownloadStatus.notStarted] removes the item.
class _FinishedEvent extends DownloadsEvent {
  const _FinishedEvent(this.id, this.status, {this.mb, this.error});
  final String id;
  final DownloadStatus status;
  final double? mb;
  final String? error;
  @override
  List<Object?> get props => [id, status, mb, error];
}
