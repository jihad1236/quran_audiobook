import 'exceptions.dart';
import 'failures.dart';

/// Single place that turns data-layer exceptions into domain failures.
Failure mapExceptionToFailure(Object error) {
  if (error is Failure) return error;
  if (error is NetworkException) return NetworkFailure(error.message);
  if (error is ServerException) return ServerFailure(error.message);
  if (error is CacheException) return CacheFailure(error.message);
  if (error is UnsupportedPlatformException) {
    return UnsupportedFailure(error.message);
  }
  return const UnexpectedFailure();
}
