import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class SignOut implements NoParamsUseCase<void> {
  const SignOut(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<void>> call() => _repository.signOut();
}
