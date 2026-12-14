import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_session.freezed.dart';

@freezed
final class AuthSession with _$AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.initials,
    required this.createdAt,
    this.role = defaultRole,
  });

  final String userId;

  final String email;

  final String displayName;

  final String initials;

  final UserRole role;

  final DateTime createdAt;

  static const UserRole defaultRole = UserRole.kid;
}
