import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class GetJourneyReaderSession implements NoParamsUseCase<AuthSession> {
  const GetJourneyReaderSession(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call() => _repository.getCurrentSession();
}
