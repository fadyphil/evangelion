import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/diagnostics/frame_timing_recorder.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class EvangelionApp extends StatefulWidget {
  const EvangelionApp({super.key, this.locale});

  final Locale? locale;

  @override
  State<EvangelionApp> createState() => _EvangelionAppState();
}

class _EvangelionAppState extends State<EvangelionApp>
    with WidgetsBindingObserver {
  late final SettingsCubit _settings = getIt<SettingsCubit>();

  late final SettingsHandle _handle = getIt<SettingsHandle>();

  StreamSubscription<SettingsState>? _subscription;

  RouterConfig<UrlState>? _routerConfig;

  AppThemeMode? _materialThemeMode;

  ReadingLanguage? _materialLanguage;

  int? _materialFontStep;

  bool? _materialReducedMotion;

  final FrameTimingRecorder? _recorder = FrameTimingRecorder.kPerfTraceEnabled
      ? FrameTimingRecorder()
      : null;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _recorder?.attach();
    _subscription = _settings.stream.listen((SettingsState state) {
      if (!mounted) return;

      _handle.announce();

      final UserSettings settings = state.settings;
      final bool materialChanged =
          settings.themeMode != _materialThemeMode ||
          settings.language != _materialLanguage ||
          settings.fontStep != _materialFontStep ||
          settings.reducedMotion != _materialReducedMotion;
      _materialThemeMode = settings.themeMode;
      _materialLanguage = settings.language;
      _materialFontStep = settings.fontStep;
      _materialReducedMotion = settings.reducedMotion;
      if (materialChanged) setState(() {});
    });

    unawaited(_settings.load());
  }

  @override
  void didChangeAccessibilityFeatures() {
    super.didChangeAccessibilityFeatures();
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    _handle.dispose();
    super.dispose();
  }

  RouterConfig<UrlState> _configFor(AppRouter router) =>
      _routerConfig ??= router.config(reevaluateListenable: router.authChanges);

  static bool _animationsEnabled(bool readerPrefersStill) =>
      !readerPrefersStill &&
      !WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .disableAnimations;

  @override
  Widget build(BuildContext context) {
    final AppRouter router = getIt<AppRouter>();
    final UserSettings settings = _handle.settings;

    return NeuralMotionScope(
      animationsEnabled: _animationsEnabled(settings.reducedMotion),

      child: SettingsScope(
        key: const Key('eva-settings-scope'),
        handle: _handle,

        child: _LumenPreferencesBridge(
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Evangelion',

            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const <Locale>[Locale('en'), Locale('ar')],

            locale:
                widget.locale ??
                (settings.language == null
                    ? null
                    : Locale(settings.language!.code)),

            theme: EvaThemeLight.theme,
            darkTheme: EvaThemeDark.theme,

            themeMode: switch (settings.themeMode) {
              AppThemeMode.light => ThemeMode.light,
              AppThemeMode.dark => ThemeMode.dark,
              AppThemeMode.system => ThemeMode.system,
            },

            builder: (BuildContext context, Widget? child) => LumenBackdrop(
              child: EvaTypeScale(
                step: settings.fontStep,
                child: child ?? const SizedBox.shrink(),
              ),
            ),

            routerConfig: _configFor(router),
          ),
        ),
      ),
    );
  }
}

class _LumenPreferencesBridge extends StatelessWidget {
  const _LumenPreferencesBridge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LumenPreferencesScope(
    key: const Key('eva-lumen-preferences-scope'),
    preferences: LumenPreferences.fromSettings(
      SettingsScope.of(context).settings,
    ),
    child: child,
  );
}
