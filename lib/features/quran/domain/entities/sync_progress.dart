import 'package:equatable/equatable.dart';

/// Progress of the bulk offline download. [currentSurahId] is the surah that
/// just finished (0 for the initial snapshot).
class SyncProgress extends Equatable {
  const SyncProgress({
    required this.done,
    required this.total,
    this.currentSurahId = 0,
  });

  final int done;
  final int total;
  final int currentSurahId;

  @override
  List<Object?> get props => [done, total, currentSurahId];
}

class OfflineLibraryStatus extends Equatable {
  const OfflineLibraryStatus({required this.done, required this.total});

  final int done;
  final int total;
  bool get isComplete => total > 0 && done >= total;

  @override
  List<Object?> get props => [done, total];
}
