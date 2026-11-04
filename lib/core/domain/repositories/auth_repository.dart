import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';

abstract interface class AuthRepository {
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Result<AuthSession>> getCurrentSession();

  Future<Result<void>> signOut();
}
