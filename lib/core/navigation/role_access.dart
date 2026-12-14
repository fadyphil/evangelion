import 'package:evangelion/core/domain/entities/user_role.dart';

abstract interface class RoleAccess {
  UserRole get role;

  bool allows(UserCapability capability);

  bool allowsRole(UserRole role, UserCapability capability);
}

final class LiveRoleAccess implements RoleAccess {
  const LiveRoleAccess(this._read);

  final UserRole Function() _read;

  @override
  UserRole get role => _read();

  @override
  bool allows(UserCapability capability) => allowsRole(role, capability);

  @override
  bool allowsRole(UserRole role, UserCapability capability) =>
      UserRole.grantsFor(role).contains(capability);
}
