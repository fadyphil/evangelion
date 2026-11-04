import 'package:evangelion/core/common/failure.dart';
import 'package:fpdart/fpdart.dart';

typedef Result<T> = Either<Failure, T>;

extension ResultUnwrap<T> on Result<T> {
  T valueOrElse(T orElse) => getOrElse((_) => orElse);

  Failure failureOrElse(Failure orElse) =>
      match((Failure f) => f, (T _) => orElse);
}
