import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:evangelion/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:evangelion/features/auth/domain/usecases/get_current_session.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_in.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_out.dart';
import 'package:injectable/injectable.dart';

@module
abstract class AuthModule {
  @lazySingleton
  AuthLocalDataSource get authLocalDataSource => AuthLocalDataSource();

  @lazySingleton
  AuthRepository get authRepository =>
      FakeAuthRepository(getIt<AuthLocalDataSource>());

  @lazySingleton
  SignIn get signIn => SignIn(getIt<AuthRepository>());

  @lazySingleton
  GetCurrentSession get getCurrentSession =>
      GetCurrentSession(getIt<AuthRepository>());

  @lazySingleton
  SignOut get signOut => SignOut(getIt<AuthRepository>());

  @lazySingleton
  RoleAccess get roleAccess => LiveRoleAccess(
    () => getIt<AuthLocalDataSource>().currentSession?.role ?? UserRole.kid,
  );
}
