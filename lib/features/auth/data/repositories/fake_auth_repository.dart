import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:evangelion/features/auth/domain/login_credentials.dart';
import 'package:fpdart/fpdart.dart';

final class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([AuthLocalDataSource? source])
    : _source = source ?? AuthLocalDataSource();

  final AuthLocalDataSource _source;

  AuthSession? _session;

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final LoginValidation verdict = LoginCredentials.from(
      email: email,
      password: password,
    ).validation();

    if (!verdict.isValid) {
      return Result<AuthSession>.left(
        Failure(kind: FailureKind.validation, message: verdict.firstError!),
      );
    }

    final AuthSession? cached = _session;
    final AuthSession session = cached != null && cached.role == role
        ? cached
        : seedAuthSession(createdAt: DateTime.now().toUtc(), role: role);
    _session = session;

    await _source.writeSession(session);
    return Result<AuthSession>.of(session);
  }

  @override
  Future<Result<AuthSession>> getCurrentSession() async {
    final AuthSession? stored = await _source.readSession();
    final AuthSession? session = _session ?? stored;
    if (session == null) {
      return const Left<Failure, AuthSession>(
        Failure(kind: FailureKind.unauthorized, message: 'Not signed in.'),
      );
    }
    return Result<AuthSession>.of(session);
  }

  @override
  Future<Result<void>> signOut() async {
    _session = null;
    await _source.clearSession();

    return const Right<Failure, void>(null);
  }
}
