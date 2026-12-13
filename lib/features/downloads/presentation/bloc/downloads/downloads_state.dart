part of 'downloads_bloc.dart';

class DownloadsState extends Equatable {
  const DownloadsState({this.items = const [], this.error});

  final List<DownloadItemEntity> items;
  final String? error;

  double get totalDownloadedMb => items
      .where((e) => e.status == DownloadStatus.completed)
      .fold(0.0, (sum, e) => sum + e.totalMb);

  Set<int> get downloadedSurahIds => {
    for (final i in items)
      if (i.status == DownloadStatus.completed) i.surahId,
  };

  DownloadItemEntity? find(int surahId, String reciterId) {
    final id = downloadId(surahId, reciterId);
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  DownloadItemEntity? byId(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  DownloadsState copyWith({
    List<DownloadItemEntity>? items,
    String? error,
    bool clearError = false,
  }) => DownloadsState(
    items: items ?? this.items,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [items, error];
}
