import 'package:dartz/dartz.dart';

import '../error/failures.dart';

/// One meaningful business operation.
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Use case that never fails with a [Failure] (e.g. reads bundled data).
abstract interface class StreamUseCase<T, Params> {
  Stream<T> call(Params params);
}

class NoParams {
  const NoParams();
}
