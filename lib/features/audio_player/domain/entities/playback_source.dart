import 'package:equatable/equatable.dart';

/// Where the audio of one ayah comes from.
class PlaybackSource extends Equatable {
  const PlaybackSource.remote(this.location) : isLocalFile = false;
  const PlaybackSource.localFile(this.location) : isLocalFile = true;

  /// URL when remote, absolute file path when [isLocalFile].
  final String location;
  final bool isLocalFile;

  @override
  List<Object?> get props => [location, isLocalFile];
}
