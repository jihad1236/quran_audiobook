import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../downloads/domain/usecases/get_local_ayah_path.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../entities/playback_source.dart';

class ResolvePlaybackSourceParams extends Equatable {
  const ResolvePlaybackSourceParams({
    required this.reciterId,
    required this.ayat,
  });

  final String reciterId;
  final AyatEntity ayat;

  @override
  List<Object?> get props => [reciterId, ayat];
}

/// Prefers the downloaded file, falls back to streaming the ayah URL.
class ResolvePlaybackSource
    implements UseCase<PlaybackSource, ResolvePlaybackSourceParams> {
  const ResolvePlaybackSource(this._getLocalAyahPath);

  final GetLocalAyahPath _getLocalAyahPath;

  static const offlineUnavailableMessage =
      'Audio is not available offline for this Ayat.';

  @override
  Future<Either<Failure, PlaybackSource>> call(
    ResolvePlaybackSourceParams params,
  ) async {
    final ayat = params.ayat;
    final local = await _getLocalAyahPath(
      LocalAyahPathParams(
        reciterId: params.reciterId,
        surahId: ayat.surahId,
        ayatNumber: ayat.ayatNumber,
      ),
    );
    final path = local.getOrElse(() => null);
    if (path != null) return Right(PlaybackSource.localFile(path));
    if (ayat.audioUrl.isNotEmpty) {
      return Right(PlaybackSource.remote(ayat.audioUrl));
    }
    return const Left(UnsupportedFailure(offlineUnavailableMessage));
  }
}
