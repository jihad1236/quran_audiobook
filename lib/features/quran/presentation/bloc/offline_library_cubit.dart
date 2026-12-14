import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/network_info.dart';
import '../../domain/entities/sync_progress.dart';
import '../../domain/usecases/offline_library_usecases.dart';

enum OfflineLibraryStatusKind {
  idle,
  syncing,
  complete,
  pausedOffline,
  failure,
}

class OfflineLibraryState extends Equatable {
  const OfflineLibraryState({
    this.status = OfflineLibraryStatusKind.idle,
    this.done = 0,
    this.total = 0,
  });

  final OfflineLibraryStatusKind status;
  final int done;
  final int total;

  bool get isComplete => status == OfflineLibraryStatusKind.complete;
  bool get isSyncing => status == OfflineLibraryStatusKind.syncing;
  double get fraction => total == 0 ? 0 : done / total;

  @override
  List<Object?> get props => [status, done, total];
}

/// App-wide background download of the whole Quran. Call [start] once after
/// the first frame; it resumes automatically when connectivity returns.
class OfflineLibraryCubit extends Cubit<OfflineLibraryState> {
  OfflineLibraryCubit({
    required this._sync,
    required this._getStatus,
    required this._network,
  }) : super(const OfflineLibraryState());

  final SyncQuranLibrary _sync;
  final GetOfflineLibraryStatus _getStatus;
  final NetworkInfo _network;

  StreamSubscription<SyncProgress>? _sub;
  StreamSubscription<bool>? _connSub;
  bool _started = false;
  bool _running = false;
  bool _cancelled = false;
  Completer<void>? _finished;

  /// Idempotent.
  Future<void> start() async {
    _cancelled = false;
    if (_started) {
      if (!_running && !state.isComplete) await _run();
      return;
    }
    _started = true;
    _connSub = _network.onConnectionChanged.listen((online) {
      if (online && !_cancelled) unawaited(_run());
    });
    await _run();
  }

  Future<void> _run() async {
    if (_running || isClosed || state.isComplete) return;
    _running = true;
    try {
      final status = await _getStatus();
      if (isClosed) return;
      if (status.isComplete) {
        emit(
          OfflineLibraryState(
            status: OfflineLibraryStatusKind.complete,
            done: status.done,
            total: status.total,
          ),
        );
        return;
      }
      if (!await _network.isConnected) {
        if (!isClosed) {
          emit(
            OfflineLibraryState(
              status: OfflineLibraryStatusKind.pausedOffline,
              done: status.done,
              total: status.total,
            ),
          );
        }
        return;
      }
      emit(
        OfflineLibraryState(
          status: OfflineLibraryStatusKind.syncing,
          done: status.done,
          total: status.total,
        ),
      );
      final finished = _finished = Completer<void>();
      _sub = _sync().listen(
        (p) {
          if (isClosed) return;
          emit(
            OfflineLibraryState(
              status: OfflineLibraryStatusKind.syncing,
              done: p.done,
              total: p.total,
            ),
          );
        },
        onError: (Object _) {},
        onDone: () {
          if (!finished.isCompleted) finished.complete();
        },
        cancelOnError: false,
      );
      await finished.future;
      _sub = null;
      _finished = null;
      if (isClosed) return;
      final after = await _getStatus();
      if (isClosed) return;
      final kind = after.isComplete
          ? OfflineLibraryStatusKind.complete
          : _cancelled
          ? OfflineLibraryStatusKind.idle
          : !await _network.isConnected
          ? OfflineLibraryStatusKind.pausedOffline
          : OfflineLibraryStatusKind.failure;
      if (isClosed) return;
      emit(
        OfflineLibraryState(status: kind, done: after.done, total: after.total),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          OfflineLibraryState(
            status: OfflineLibraryStatusKind.failure,
            done: state.done,
            total: state.total,
          ),
        );
      }
    } finally {
      _running = false;
    }
  }

  /// Stops the current download (state returns to idle); [start] resumes.
  Future<void> cancel() async {
    _cancelled = true;
    await _sub?.cancel();
    _sub = null;
    final f = _finished;
    if (f != null && !f.isCompleted) f.complete();
  }

  @override
  Future<void> close() async {
    await _connSub?.cancel();
    await _sub?.cancel();
    return super.close();
  }
}
