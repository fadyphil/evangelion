import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class SignIn implements UseCase<SignInParams, AuthSession> {
  const SignIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthSession>> call(SignInParams params) => _repository.signIn(
    email: params.email,
    password: params.password,
    role: params.role,
  );
}

final class SignInParams {
  const SignInParams({
    required this.email,
    required this.password,
    required this.role,
  });

  final String email;

  final String password;

  final UserRole role;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignInParams &&
          other.email == email &&
          other.password == password &&
          other.role == role;

  @override
  int get hashCode => Object.hash(email, password, role);

  @override
  String toString() =>
      'SignInParams(email: $email, password: ********, role: ${role.name})';
}
