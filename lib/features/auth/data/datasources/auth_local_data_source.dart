import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';

final class AuthLocalDataSource {
  AuthLocalDataSource();

  AuthSession? _session;

  AuthSession? get currentSession => _session;

  Future<AuthSession?> readSession() async => _session;

  Future<void> writeSession(AuthSession session) async => _session = session;

  Future<void> clearSession() async => _session = null;
}

const String kSeedUserId = '11111111-1111-1111-1111-111111111111';

const int kSeedGroupId = 3;

const UserRole kSeedUserRole = UserRole.kid;

const String kSeedEmail = 'david.mina@evangelion.app';

const String kSeedDisplayName = 'David Mina';

AuthSession seedAuthSession({
  required DateTime createdAt,
  UserRole role = UserRole.kid,
}) => AuthSession(
  userId: kSeedUserId,
  email: kSeedEmail,
  displayName: kSeedDisplayName,
  initials: 'DM',
  createdAt: createdAt,
  role: role,
);
