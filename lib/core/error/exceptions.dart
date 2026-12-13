/// Infrastructure errors thrown by data sources. Repositories translate these
/// into [Failure]s (see `failures.dart`).
class ServerException implements Exception {
  const ServerException([this.message = 'Server error', this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  const NetworkException([this.message = 'No internet connection']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

class CacheException implements Exception {
  const CacheException([this.message = 'Cache error']);

  final String message;

  @override
  String toString() => 'CacheException: $message';
}

/// The requested capability does not exist on this platform (e.g. file
/// downloads on web).
class UnsupportedPlatformException implements Exception {
  const UnsupportedPlatformException([this.message = 'Not supported here']);

  final String message;

  @override
  String toString() => 'UnsupportedPlatformException: $message';
}
