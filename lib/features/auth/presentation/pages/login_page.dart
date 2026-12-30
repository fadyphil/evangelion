import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/landing_route.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/auth/presentation/widgets/role_picker.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum LoginOutcome { signedIn, cancelled }

typedef LoginResultCallback = void Function(LoginOutcome outcome);

@RoutePage()
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, this.onResult, this.bloc});

  final LoginResultCallback? onResult;

  final AuthBloc? bloc;

  static const String kWordmarkText = 'EVANGELION';

  static const String kTaglineText = 'the word · illuminated';

  static const String kFooterText = 'αω · nocturne v1.2';

  static const String kGhostGoogle = 'GOOGLE';
  static const String kGhostApple = 'APPLE';

  static const double kRootGutter = 34;

  static const double kWordmarkSize = 26;

  static const double kWordmarkTracking = 7.8;

  static const double kMarkToTagGap = 6;

  static const double kTagToFieldsGap = 34;

  static const double kFieldGap = 14;

  static const double kRolePickerToCtaGap = 8;

  static const double kGhostsGap = 10;

  static const double kGhostsTopGap = 14;

  static const double kFooterBottomGap = 26;

  static String ctaFamilyFor(ReadingLanguage language) => switch (language) {
    ReadingLanguage.english => EvaTypography.uiFamily,
    ReadingLanguage.arabic => EvaTypography.arabicFamily,
  };

  @override
  Widget build(BuildContext context) {
    final AuthBloc resolved =
        bloc ?? (getIt<AuthBloc>()..add(const AuthStarted()));
    final Widget form = BlocProvider<AuthBloc>.value(
      value: resolved,
      child: _LoginForm(onResult: onResult),
    );

    return NeuralScaffold(
      padding: const EdgeInsets.symmetric(horizontal: kRootGutter),

      overlay: const _Footer(),
      child: form,
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.onResult});

  final LoginResultCallback? onResult;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm>
    with SingleTickerProviderStateMixin {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  final List<VoidCallback> _controllerListeners = <VoidCallback>[];

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: EvaShake.duration,
  );

  final EvaShake _shakeCurve = const EvaShake();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AuthBloc bloc = context.read<AuthBloc>();

    for (final VoidCallback listener in _controllerListeners) {
      _email.removeListener(listener);
      _password.removeListener(listener);
    }
    _controllerListeners
      ..clear()
      ..add(() => bloc.add(AuthEmailChanged(_email.text)))
      ..add(() => bloc.add(AuthPasswordChanged(_password.text)));

    _email.addListener(_controllerListeners[0]);
    _password.addListener(_controllerListeners[1]);
  }

  @override
  void dispose() {
    for (final VoidCallback listener in _controllerListeners) {
      _email.removeListener(listener);
      _password.removeListener(listener);
    }
    _email.dispose();
    _password.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _submit(AuthBloc bloc, {required bool formIsValid}) {
    if (!formIsValid) {
      _playShake();
    }
    bloc.add(const AuthSubmitted());
  }

  void _playShake() {
    if (MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _shake
      ..reset()
      ..forward();
  }

  void _landOnOwnRoute(BuildContext context, UserRole role) {
    final StackRouterScope? scope = StackRouterScope.of(context);
    if (scope == null) {
      return;
    }
    final StackRouter router = scope.controller;
    final String landing = landingRouteFor(role);

    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (!mounted) {
        return;
      }
      if (router.currentPath == landing) {
        return;
      }
      unawaited(router.replacePath<void>(landing));
    });
  }

  @override
  Widget build(BuildContext context) {
    final Locale locale = Localizations.localeOf(context);
    final AppLocalizations strings = context.l10n;

    final ReadingLanguage language = ReadingLanguage.forLocale(
      locale.languageCode,
    );

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          previous.status != current.status,
      listener: (BuildContext context, AuthState state) {
        if (!state.isSignedIn) {
          return;
        }

        final LoginResultCallback? report = widget.onResult;
        (report ?? _nothing)(LoginOutcome.signedIn);

        final AuthSession? session = state.session;
        if (session == null) {
          return;
        }
        _landOnOwnRoute(context, session.role);
      },
      builder: (BuildContext context, AuthState state) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _Wordmark(),
                      const SizedBox(height: LoginPage.kMarkToTagGap),
                      Center(
                        child: Text(
                          monoCapsText(
                            LoginPage.kTaglineText,
                            Directionality.of(context),
                          ),
                          style: EvaTypography.monoCaps(context.colors)
                              .copyWith(color: context.colors.ink2),
                        ),
                      ),
                      const SizedBox(height: LoginPage.kTagToFieldsGap),
                      EvaTextField(
                        label: strings.authEmailLabel,

                        showLabel: false,
                        controller: _email,
                        hintText: strings.authEmailHint,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,

                        errorText: state.emailError == null
                            ? null
                            : strings.authEmailInvalid,
                        onSubmitted: (String _) => _submit(
                          context.read<AuthBloc>(),
                          formIsValid: state.canSubmit,
                        ),
                      ),
                      const SizedBox(height: LoginPage.kFieldGap),
                      EvaTextField(
                        label: strings.authPasswordLabel,
                        showLabel: false,
                        controller: _password,
                        hintText: strings.authPasswordHint,

                        obscureText: !state.isPasswordVisible,
                        textInputAction: TextInputAction.done,
                        errorText: state.passwordError == null
                            ? null
                            : strings.authPasswordTooShort,
                        onSubmitted: (String _) => _submit(
                          context.read<AuthBloc>(),
                          formIsValid: state.canSubmit,
                        ),
                      ),
                      const SizedBox(height: LoginPage.kFieldGap),

                      RolePicker(
                        selected: state.role,
                        onChanged: (UserRole role) =>
                            context.read<AuthBloc>().add(AuthRoleChanged(role)),
                      ),
                      const SizedBox(height: LoginPage.kRolePickerToCtaGap),

                      AnimatedBuilder(
                        animation: _shake,
                        builder: (BuildContext context, Widget? _) {
                          return Transform.translate(
                            offset: Offset(
                              _shakeCurve.transform(_shake.value),
                              0,
                            ),
                            child: EvaButton(
                              label: strings.authEnterTheWord,
                              labelFamily: LoginPage.ctaFamilyFor(language),

                              onPressed: state.isBusy
                                  ? null
                                  : () => _submit(
                                      context.read<AuthBloc>(),
                                      formIsValid: state.canSubmit,
                                    ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: LoginPage.kGhostsTopGap),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _GhostPill(
                              label: LoginPage.kGhostGoogle,
                              suffix: strings.authUnavailableSuffix,
                            ),
                          ),
                          const SizedBox(width: LoginPage.kGhostsGap),
                          Expanded(
                            child: _GhostPill(
                              label: LoginPage.kGhostApple,
                              suffix: strings.authUnavailableSuffix,
                            ),
                          ),
                        ],
                      ),
                      if (state.formError
                          case final String message) ...<Widget>[
                        const SizedBox(height: LoginPage.kFieldGap),
                        _FormError(message: message),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _GhostPill extends StatelessWidget {
  const _GhostPill({required this.label, required this.suffix});

  final String label;

  final String suffix;

  @override
  Widget build(BuildContext context) => EvaButton(
    label: label,

    variant: EvaButtonVariant.ghost,

    labelFamily: EvaTypography.monoFamily,
    semanticLabel: '$label — $suffix',
  );
}

class _Wordmark extends StatefulWidget {
  const _Wordmark();

  @override
  State<_Wordmark> createState() => _WordmarkState();
}

class _WordmarkState extends State<_Wordmark>
    with SingleTickerProviderStateMixin {
  static const Duration _entrance = Duration(milliseconds: 910);

  static const double _rise = 16;

  static const Duration _stagger = Duration(milliseconds: 40);

  static const Duration _letter = Duration(milliseconds: 550);

  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: _entrance,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Text> letters = <Text>[
      for (final String character in LoginPage.kWordmarkText.split(''))
        Text(
          character,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontFamily: EvaTypography.uiFamily,
            fontSize: LoginPage.kWordmarkSize,
            fontWeight: FontWeight.w800,
            letterSpacing: LoginPage.kWordmarkTracking,
            color: context.colors.ink,
          ),
        ),
    ];

    return ListenableBuilder(
      listenable: _clock,
      builder: (BuildContext context, Widget? _) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(
              left: -26,
              right: -26,
              top: -18,
              bottom: -18,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: <Color>[
                      context.colors.ember.withValues(alpha: 0.28),
                      context.colors.ember.withValues(alpha: 0.10),
                      context.colors.ember.withValues(alpha: 0),
                    ],
                    stops: const <double>[0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < letters.length; i++)
                    _EntranceLetter(
                      clock: _clock,
                      index: i,
                      letter: letters[i],
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EntranceLetter extends StatelessWidget {
  const _EntranceLetter({
    required this.clock,
    required this.index,
    required this.letter,
  });

  final AnimationController clock;
  final int index;
  final Text letter;

  @override
  Widget build(BuildContext context) {
    final int startMs = index * _WordmarkState._stagger.inMilliseconds;
    final int totalMs = _WordmarkState._entrance.inMilliseconds;
    final Animation<double> progress = clock.drive(
      CurveTween(
        curve: Interval(
          startMs / totalMs,
          (startMs + _WordmarkState._letter.inMilliseconds) / totalMs,
          curve: EvaMotion.interactiveCurve,
        ),
      ),
    );

    return AnimatedBuilder(
      animation: clock,
      builder: (BuildContext context, Widget? _) => Transform.translate(
        offset: Offset(0, _WordmarkState._rise * (1 - progress.value)),
        child: Opacity(opacity: progress.value, child: letter),
      ),
    );
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.error_outline,
          size: EvaSpacing.lg,
          color: context.colors.err,
        ),
        const SizedBox(width: EvaSpacing.xs),
        Expanded(
          child: Text(
            message,
            style: arabicAware(
              Theme.of(context).textTheme.bodySmall!,
              Directionality.of(context),
            ).copyWith(color: context.colors.errInk),
          ),
        ),
      ],
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: Padding(
      padding: const EdgeInsets.only(bottom: LoginPage.kFooterBottomGap),
      child: Text(
        monoCapsText(LoginPage.kFooterText, Directionality.of(context)),
        textAlign: TextAlign.center,

        style: EvaTypography.monoCaps(context.colors)
            .copyWith(color: context.colors.ink2),
      ),
    ),
  );
}

void _nothing(LoginOutcome outcome) {}
