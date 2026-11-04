import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_credentials.freezed.dart';

@freezed
final class LoginCredentials with _$LoginCredentials {
  const LoginCredentials({required this.email, required this.password});

  factory LoginCredentials.from({
    required String email,
    required String password,
  }) => LoginCredentials(email: email.trim(), password: password);

  final String email;

  final String password;

  LoginValidation validation() =>
      validateLogin(email: email, password: password);

  @override
  String toString() => 'LoginCredentials(email: $email, password: ********)';
}

const int kMinPasswordLength = 4;

const String kShortPasswordMessage = 'password too short';

const String kInvalidEmailMessage = 'email looks incomplete';

@freezed
final class LoginValidation with _$LoginValidation {
  const LoginValidation({this.emailError, this.passwordError});

  final String? emailError;

  final String? passwordError;

  bool get isValid => emailError == null && passwordError == null;

  String? get firstError => emailError ?? passwordError;
}

LoginValidation validateLogin({
  required String email,
  required String password,
}) => LoginValidation(
  emailError: _emailError(email.trim()),
  passwordError: _passwordError(password),
);

String? _emailError(String email) {
  if (email.isEmpty) {
    return kInvalidEmailMessage;
  }
  final int at = email.lastIndexOf('@');
  if (at <= 0 || at == email.length - 1) {
    return kInvalidEmailMessage;
  }
  final String domain = email.substring(at + 1);
  final int dot = domain.indexOf('.');
  if (dot <= 0 || dot == domain.length - 1) {
    return kInvalidEmailMessage;
  }
  return null;
}

String? _passwordError(String password) {
  if (password.length < kMinPasswordLength) {
    return kShortPasswordMessage;
  }
  return null;
}
