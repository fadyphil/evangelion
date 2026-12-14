import 'package:evangelion/core/common/result.dart';

abstract interface class UseCase<In, Out> {
  Future<Result<Out>> call(In params);
}

abstract interface class NoParamsUseCase<Out> {
  Future<Result<Out>> call();
}
