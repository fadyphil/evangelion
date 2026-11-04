library;

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/features/auth/domain/login_credentials.dart';
import 'package:evangelion/features/auth/domain/usecases/get_current_session.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_in.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_bloc.freezed.dart';

enum AuthSessionStatus { unknown, signedOut, signingIn, signedIn }

@freezed
sealed class AuthEvent with _$AuthEvent {
  const AuthEvent._();
}

@freezed
final class AuthStarted extends AuthEvent with _$AuthStarted {
  const AuthStarted() : super._();
}

@freezed
final class AuthEmailChanged extends AuthEvent with _$AuthEmailChanged {
  const AuthEmailChanged(this.email) : super._();

  final String email;
}

@freezed
final class AuthPasswordChanged extends AuthEvent with _$AuthPasswordChanged {
  const AuthPasswordChanged(this.password) : super._();

  final String password;

  @override
  String toString() => 'AuthPasswordChanged(password: ********)';
}

@freezed
final class AuthPasswordVisibilityToggled extends AuthEvent
    with _$AuthPasswordVisibilityToggled {
  const AuthPasswordVisibilityToggled() : super._();
}

@freezed
final class AuthRoleChanged extends AuthEvent with _$AuthRoleChanged {
  const AuthRoleChanged(this.role) : super._();

  final UserRole role;
}

@freezed
final class AuthSubmitted extends AuthEvent with _$AuthSubmitted {
  const AuthSubmitted() : super._();
}

@freezed
final class AuthSignedOut extends AuthEvent with _$AuthSignedOut {
  const AuthSignedOut() : super._();
}

@Freezed(copyWith: false)
final class AuthState with _$AuthState {
  const AuthState({
    this.status = AuthSessionStatus.unknown,
    this.email = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.emailTouched = false,
    this.passwordTouched = false,
    this.emailError,
    this.passwordError,
    this.formError,
    this.session,
    this.role = AuthSession.defaultRole,
  });

  final AuthSessionStatus status;

  final String email;

  final String password;

  final bool isPasswordVisible;

  final bool emailTouched;

  final bool passwordTouched;

  final String? emailError;

  final String? passwordError;

  final String? formError;

  final AuthSession? session;

  final UserRole role;

  bool get isSignedIn => status == AuthSessionStatus.signedIn;

  bool get isBusy => status == AuthSessionStatus.signingIn;

  bool get isValid => validateLogin(email: email, password: password).isValid;

  bool get canSubmit =>
      !isBusy && email.trim().isNotEmpty && password.isNotEmpty && isValid;

  AuthState withFormError(String? formError) => AuthState(
    status: status,
    email: email,
    password: password,
    isPasswordVisible: isPasswordVisible,
    emailTouched: emailTouched,
    passwordTouched: passwordTouched,
    emailError: emailError,
    passwordError: passwordError,
    formError: formError,
    session: session,
    role: role,
  );

  AuthState copyWith({
    AuthSessionStatus? status,
    String? email,
    String? password,
    bool? isPasswordVisible,
    bool? emailTouched,
    bool? passwordTouched,
    UserRole? role,
  }) => AuthState(
    status: status ?? this.status,
    email: email ?? this.email,
    password: password ?? this.password,
    isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
    emailTouched: emailTouched ?? this.emailTouched,
    passwordTouched: passwordTouched ?? this.passwordTouched,
    emailError: emailError,
    passwordError: passwordError,
    formError: formError,
    session: session,
    role: role ?? this.role,
  );

  @override
  String toString() =>
      'AuthState(status: ${status.name}, email: $email, password: ********, '
      'emailError: $emailError, passwordError: $passwordError, '
      'formError: $formError, signedIn: $isSignedIn, role: ${role.name})';
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required SignIn signIn,
    required GetCurrentSession getCurrentSession,
    required SignOut signOut,
  }) : this._(signIn, getCurrentSession, signOut);

  AuthBloc._(this._signIn, this._getCurrentSession, this._signOut)
    : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthEmailChanged>(_onEmailChanged);
    on<AuthPasswordChanged>(_onPasswordChanged);
    on<AuthPasswordVisibilityToggled>(_onVisibilityToggled);
    on<AuthRoleChanged>(_onRoleChanged);
    on<AuthSubmitted>(_onSubmitted);
    on<AuthSignedOut>(_onSignedOut);
  }

  final SignIn _signIn;
  final GetCurrentSession _getCurrentSession;
  final SignOut _signOut;

  int _sessionGeneration = 0;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final Result<AuthSession> current = await _getCurrentSession();
    switch (current) {
      case Right<Failure, AuthSession>(:final AuthSession value):
        emit(
          AuthState(
            status: AuthSessionStatus.signedIn,
            session: value,
            role: value.role,
          ),
        );
      case Left<Failure, AuthSession>():
        emit(state.copyWith(status: AuthSessionStatus.signedOut));
    }
  }

  void _onEmailChanged(AuthEmailChanged event, Emitter<AuthState> emit) {
    emit(_revalidated(state.copyWith(email: event.email, emailTouched: true)));
  }

  void _onPasswordChanged(AuthPasswordChanged event, Emitter<AuthState> emit) {
    emit(
      _revalidated(
        state.copyWith(password: event.password, passwordTouched: true),
      ),
    );
  }

  void _onVisibilityToggled(
    AuthPasswordVisibilityToggled event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onRoleChanged(AuthRoleChanged event, Emitter<AuthState> emit) {
    if (event.role == state.role) {
      return;
    }
    emit(state.copyWith(role: event.role));
  }

  Future<void> _onSubmitted(
    AuthSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isBusy) {
      return;
    }

    final AuthSessionStatus before = state.status;

    if (!state.isValid) {
      emit(
        _revalidated(
          state.copyWith(emailTouched: true, passwordTouched: true),
          revealAll: true,
        ).withFormError(null),
      );
      return;
    }

    emit(
      _revalidated(
        state.copyWith(status: AuthSessionStatus.signingIn),
        revealAll: true,
      ).withFormError(null),
    );

    final int generation = _sessionGeneration;

    final Result<AuthSession> result = await _signIn(
      SignInParams(
        email: state.email,
        password: state.password,

        role: state.role,
      ),
    );

    if (generation != _sessionGeneration) {
      return;
    }

    switch (result) {
      case Right<Failure, AuthSession>(:final AuthSession value):
        emit(
          AuthState(
            status: AuthSessionStatus.signedIn,
            session: value,
            role: value.role,
          ),
        );
      case Left<Failure, AuthSession>(value: final failure):
        emit(
          _revalidated(
            state.copyWith(status: before),
            revealAll: true,
          ).withFormError(failure.message),
        );
    }
  }

  Future<void> _onSignedOut(
    AuthSignedOut event,
    Emitter<AuthState> emit,
  ) async {
    _sessionGeneration++;
    await _signOut();

    emit(const AuthState(status: AuthSessionStatus.signedOut));
  }

  AuthState _revalidated(AuthState next, {bool revealAll = false}) {
    final LoginValidation verdict = validateLogin(
      email: next.email,
      password: next.password,
    );
    return AuthState(
      status: next.status,
      email: next.email,
      password: next.password,
      isPasswordVisible: next.isPasswordVisible,
      emailTouched: next.emailTouched,
      passwordTouched: next.passwordTouched,
      emailError: (next.emailTouched || revealAll) ? verdict.emailError : null,
      passwordError: (next.passwordTouched || revealAll)
          ? verdict.passwordError
          : null,
      formError: next.formError,
      session: next.session,
      role: next.role,
    );
  }
}
