import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/dio_client.dart';
import '../../../data/models/download_model.dart';
import '../../../data/models/reciter_model.dart';
import '../../../data/models/surah_model.dart';
import '../../../data/repositories/quran_repository.dart';
import '../../../data/services/audio_storage.dart';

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
  final SurahModel surah;
  final ReciterModel reciter;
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

class _FinishedEvent extends DownloadsEvent {
  const _FinishedEvent(this.id, this.status, {this.mb, this.error});
  final String id;
  final DownloadStatus status;
  final double? mb;
  final String? error;
  @override
  List<Object?> get props => [id, status, mb, error];
}

class DownloadsState extends Equatable {
  const DownloadsState({this.items = const [], this.error});

  final List<DownloadModel> items;
  final String? error;

  double get totalDownloadedMb => items
      .where((e) => e.status == DownloadStatus.completed)
      .fold(0.0, (sum, e) => sum + e.totalMb);

  Set<int> get downloadedSurahIds => {
    for (final i in items)
      if (i.status == DownloadStatus.completed) i.surahId,
  };

  DownloadModel? find(int surahId, String reciterId) {
    for (final i in items) {
      if (i.surahId == surahId && i.reciterId == reciterId) return i;
    }
    return null;
  }

  DownloadsState copyWith({
    List<DownloadModel>? items,
    String? error,
    bool clearError = false,
  }) => DownloadsState(
    items: items ?? this.items,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  List<Object?> get props => [items, error];
}

String downloadId(int surahId, String reciterId) => '$reciterId:$surahId';

class DownloadsBloc extends Bloc<DownloadsEvent, DownloadsState> {
  DownloadsBloc({
    required QuranRepository repository,
    required DioClient dioClient,
  }) : _repository = repository,
       _dio = dioClient,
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

  final QuranRepository _repository;
  final DioClient _dio;
  final Map<String, CancelToken> _tokens = {};
  final _storage = AudioStorage.instance;

  static double _mb(int bytes) =>
      double.parse((bytes / (1024 * 1024)).toStringAsFixed(1));

  Future<void> _onLoad(
    LoadDownloadsEvent event,
    Emitter<DownloadsState> emit,
  ) async {
    try {
      final done = await _storage.completed();
      final items = <DownloadModel>[];
      for (final (rid, sid) in done) {
        final bytes = await _storage.surahBytes(rid, sid);
        items.add(
          DownloadModel(
            id: downloadId(sid, rid),
            surahId: sid,
            surahName: 'Surah $sid',
            reciterId: rid,
            reciterName: 'Reciter $rid',
            totalMb: _mb(bytes),
            progress: 1,
            status: DownloadStatus.completed,
          ),
        );
      }
      // Enrich names (best effort; works offline from bundled data).
      emit(state.copyWith(items: items));
    } catch (_) {}
  }

  void _replace(
    Emitter<DownloadsState> emit,
    String id,
    DownloadModel Function(DownloadModel) f,
  ) {
    emit(
      state.copyWith(
        items: [for (final i in state.items) i.id == id ? f(i) : i],
      ),
    );
  }

  void _onStart(StartDownloadEvent event, Emitter<DownloadsState> emit) {
    final id = downloadId(event.surah.id, event.reciter.id);
    final existing = state.items.where((e) => e.id == id).firstOrNull;
    if (existing?.status == DownloadStatus.downloading ||
        existing?.status == DownloadStatus.completed) {
      return;
    }
    final item = DownloadModel(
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
    unawaited(_run(item));
  }

  void _onResume(ResumeDownloadEvent event, Emitter<DownloadsState> emit) {
    final item = state.items.where((e) => e.id == event.id).firstOrNull;
    if (item == null || item.status == DownloadStatus.downloading) return;
    _replace(
      emit,
      event.id,
      (i) => i.copyWith(status: DownloadStatus.downloading),
    );
    unawaited(_run(item.copyWith(status: DownloadStatus.downloading)));
  }

  void _onPause(PauseDownloadEvent event, Emitter<DownloadsState> emit) {
    _tokens.remove(event.id)?.cancel('paused');
    _replace(emit, event.id, (i) => i.copyWith(status: DownloadStatus.paused));
  }

  Future<void> _onDelete(
    DeleteDownloadEvent event,
    Emitter<DownloadsState> emit,
  ) async {
    _tokens.remove(event.id)?.cancel('deleted');
    final item = state.items.where((e) => e.id == event.id).firstOrNull;
    emit(
      state.copyWith(
        items: state.items.where((e) => e.id != event.id).toList(),
      ),
    );
    if (item != null) {
      await _storage.deleteSurah(item.reciterId, item.surahId);
    }
  }

  void _onProgress(_ProgressEvent event, Emitter<DownloadsState> emit) {
    _replace(emit, event.id, (i) {
      if (i.status != DownloadStatus.downloading) return i;
      return i.copyWith(progress: event.progress);
    });
  }

  void _onFinished(_FinishedEvent event, Emitter<DownloadsState> emit) {
    _tokens.remove(event.id);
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

  /// Downloads missing files one by one; already-saved files are skipped,
  /// so pause/resume (and retry after a failure) continue where they stopped.
  Future<void> _run(DownloadModel item) async {
    final token = CancelToken();
    _tokens[item.id]?.cancel('replaced');
    _tokens[item.id] = token;
    try {
      final urls = await _repository.fetchAyahAudioUrls(
        item.surahId,
        item.reciterId,
      );
      final dir = await _storage.surahDir(item.reciterId, item.surahId);
      await dir.create(recursive: true);
      for (var i = 0; i < urls.length; i++) {
        if (token.isCancelled) return;
        final file = await _storage.ayahFile(
          item.reciterId,
          item.surahId,
          i + 1,
        );
        if (!await file.exists()) {
          final part = '${file.path}.part';
          await _dio.downloadFile(urls[i], part, cancelToken: token);
          await File(part).rename(file.path);
        }
        if (!isClosed) add(_ProgressEvent(item.id, (i + 1) / urls.length));
      }
      await (await _storage.doneMarker(
        item.reciterId,
        item.surahId,
      )).writeAsString('ok');
      final bytes = await _storage.surahBytes(item.reciterId, item.surahId);
      if (!isClosed) {
        add(_FinishedEvent(item.id, DownloadStatus.completed, mb: _mb(bytes)));
      }
    } on ApiException catch (e) {
      if (token.isCancelled || isClosed) return;
      add(_FinishedEvent(item.id, DownloadStatus.paused, error: e.message));
    } catch (e) {
      if (token.isCancelled || isClosed) return;
      add(
        _FinishedEvent(
          item.id,
          DownloadStatus.paused,
          error: 'Download failed. Tap resume to retry.',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    for (final t in _tokens.values) {
      t.cancel('closed');
    }
    return super.close();
  }
}
