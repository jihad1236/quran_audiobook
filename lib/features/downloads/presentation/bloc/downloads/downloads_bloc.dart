import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../quran/domain/entities/reciter_entity.dart';
import '../../../../quran/domain/entities/surah_entity.dart';
import '../../../domain/entities/download_item_entity.dart';
import '../../../domain/entities/download_progress_entity.dart';
import '../../../domain/usecases/cancel_surah_download.dart';
import '../../../domain/usecases/delete_download.dart';
import '../../../domain/usecases/download_surah.dart';
import '../../../domain/usecases/get_completed_downloads.dart';
import '../../../domain/usecases/surah_download_params.dart';

export '../../../domain/entities/download_item_entity.dart';

part 'downloads_event.dart';
part 'downloads_state.dart';

class DownloadsBloc extends Bloc<DownloadsEvent, DownloadsState> {
  DownloadsBloc({
    required GetCompletedDownloads getCompletedDownloads,
    required DownloadSurah downloadSurah,
    required CancelSurahDownload cancelSurahDownload,
    required DeleteDownload deleteDownload,
  }) : _getCompleted = getCompletedDownloads,
       _download = downloadSurah,
       _cancel = cancelSurahDownload,
       _delete = deleteDownload,
       super(const DownloadsState()) {
    on<LoadDownloadsEvent>(_onLoad);
    on<StartDownloadEvent>(_onStart);
    on<ResumeDownloadEvent>(_onResume);
    on<PauseDownloadEvent>(_onPause);
    on<DeleteDownloadEvent>(_onDelete);
    on<_ProgressEvent>(_onProgress);
    on<_FinishedEvent>(_onFinished);
    add(const LoadDownloadsEvent());
  }

  final GetCompletedDownloads _getCompleted;
  final DownloadSurah _download;
  final CancelSurahDownload _cancel;
  final DeleteDownload _delete;

  final Map<String, StreamSubscription<Either<Failure, DownloadProgressEntity>>>
  _subs = {};
  final Map<String, ({double progress, int atMs})> _lastTick = {};
  final Stopwatch _clock = Stopwatch()..start();

  /// Progress is emitted at most every 4% or 200 ms, never per chunk.
  static const _minStep = 0.04;
  static const _minGapMs = 200;

  static double _mb(int bytes) =>
      double.parse((bytes / (1024 * 1024)).toStringAsFixed(1));

  static SurahDownloadParams _params(DownloadItemEntity i) =>
      SurahDownloadParams(reciterId: i.reciterId, surahId: i.surahId);

  Future<void> _onLoad(
    LoadDownloadsEvent event,
    Emitter<DownloadsState> emit,
  ) async {
    final result = await _getCompleted(const NoParams());
    result.fold((f) => emit(state.copyWith(error: f.message)), (done) {
      final doneIds = {for (final d in done) d.id};
      emit(
        state.copyWith(
          items: [
            for (final i in state.items)
              if (!doneIds.contains(i.id)) i,
            ...done,
          ],
        ),
      );
    });
  }

  void _replace(
    Emitter<DownloadsState> emit,
    String id,
    DownloadItemEntity Function(DownloadItemEntity) f,
  ) {
    emit(
      state.copyWith(
        items: [for (final i in state.items) i.id == id ? f(i) : i],
      ),
    );
  }

  void _onStart(StartDownloadEvent event, Emitter<DownloadsState> emit) {
    final id = downloadId(event.surah.id, event.reciter.id);
    final existing = state.byId(id);
    if (existing?.status == DownloadStatus.downloading ||
        existing?.status == DownloadStatus.completed) {
      return;
    }
    final item = DownloadItemEntity(
      id: id,
      surahId: event.surah.id,
      surahName: event.surah.nameEnglish,
      reciterId: event.reciter.id,
      reciterName: event.reciter.name,
      totalMb: 0,
      progress: existing?.progress ?? 0,
      status: DownloadStatus.downloading,
    );
    emit(
      state.copyWith(
        clearError: true,
        items: [item, ...state.items.where((e) => e.id != id)],
      ),
    );
    _run(item);
  }

  void _onResume(ResumeDownloadEvent event, Emitter<DownloadsState> emit) {
    final item = state.byId(event.id);
    if (item == null || item.status == DownloadStatus.downloading) return;
    _replace(
      emit,
      event.id,
      (i) => i.copyWith(status: DownloadStatus.downloading),
    );
    _run(item.copyWith(status: DownloadStatus.downloading));
  }

  Future<void> _onPause(
    PauseDownloadEvent event,
    Emitter<DownloadsState> emit,
  ) async {
    final item = state.byId(event.id);
    await _stop(event.id, item);
    _replace(emit, event.id, (i) => i.copyWith(status: DownloadStatus.paused));
  }

  Future<void> _onDelete(
    DeleteDownloadEvent event,
    Emitter<DownloadsState> emit,
  ) async {
    final item = state.byId(event.id);
    _forget(event.id);
    emit(
      state.copyWith(
        items: state.items.where((e) => e.id != event.id).toList(),
      ),
    );
    if (item != null) await _delete(_params(item));
  }

  void _onProgress(_ProgressEvent event, Emitter<DownloadsState> emit) {
    _replace(emit, event.id, (i) {
      if (i.status != DownloadStatus.downloading) return i;
      return i.copyWith(progress: event.progress);
    });
  }

  void _onFinished(_FinishedEvent event, Emitter<DownloadsState> emit) {
    _forget(event.id);
    if (event.status == DownloadStatus.notStarted) {
      emit(
        state.copyWith(
          error: event.error,
          items: state.items.where((e) => e.id != event.id).toList(),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        error: event.error,
        items: [
          for (final i in state.items)
            if (i.id != event.id)
              i
            else
              i.copyWith(
                status: event.status,
                totalMb: event.mb,
                progress: event.status == DownloadStatus.completed
                    ? 1
                    : i.progress,
              ),
        ],
      ),
    );
  }

  /// Starts (or restarts) the download stream of [item]. Already-saved files
  /// are skipped by the repository, so pause/resume and retry continue where
  /// they stopped.
  void _run(DownloadItemEntity item) {
    _forget(item.id);
    _subs[item.id] = _download(_params(item)).listen((result) {
      if (isClosed) return;
      result.fold(
        (failure) => add(
          _FinishedEvent(
            item.id,
            failure is UnsupportedFailure
                ? DownloadStatus.notStarted
                : DownloadStatus.paused,
            error: failure.message,
          ),
        ),
        (p) {
          if (p.isDone) {
            add(
              _FinishedEvent(
                item.id,
                DownloadStatus.completed,
                mb: _mb(p.totalBytes!),
              ),
            );
          } else if (_shouldEmit(item.id, p.progress)) {
            add(_ProgressEvent(item.id, p.progress));
          }
        },
      );
    });
  }

  bool _shouldEmit(String id, double progress) {
    final now = _clock.elapsedMilliseconds;
    final last = _lastTick[id];
    if (last != null &&
        progress - last.progress < _minStep &&
        now - last.atMs < _minGapMs) {
      return false;
    }
    _lastTick[id] = (progress: progress, atMs: now);
    return true;
  }

  void _forget(String id) {
    _subs.remove(id)?.cancel();
    _lastTick.remove(id);
  }

  Future<void> _stop(String id, DownloadItemEntity? item) async {
    _forget(id);
    if (item != null) await _cancel(_params(item));
  }

  @override
  Future<void> close() {
    for (final id in _subs.keys.toList()) {
      final item = state.byId(id);
      _forget(id);
      if (item != null) unawaited(_cancel(_params(item)));
    }
    return super.close();
  }
}
