import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/app/sky_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/diagnostics/frame_timing_recorder.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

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

      child: SkyScope(
        key: const Key('eva-sky-scope'),
        handle: getIt<SkyHandle>(),
        child: SettingsScope(
          key: const Key('eva-settings-scope'),
          handle: _handle,

          // ## THE **LIGHT WORKSHOP** NEEDS ITS OWN BRIDGE
          //
          // `build` re-runs only for the four settings `materialChanged` watches,
          // so the ten light-workshop fields and `vespersAutoDim` would never
          // reach `LumenPreferencesScope`: `/settings` moved the store and the
          // aurora kept the value from the last material change. The bridge is a
          // dependent of `SettingsScope`, so it rebuilds on every `announce` and
          // republishes the preferences; the scope's structural comparison then
          // decides whether the aurora actually changes. Its `child` is the same
          // `MaterialApp.router` instance, so a hue change does not rebuild the
          // app around it.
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
      ),
    );
  }
}

/// Republishes the reader's **light-workshop** preferences without rebuilding
/// the app around them.
///
/// ## WHY IT EXISTS
///
/// [_EvangelionAppState.build] re-runs only when one of the four settings
/// `materialChanged` names changes — theme, language, font step, reduced motion.
/// The aurora's ten fields (`shaderEnabled`, the curtain's shape, reach, glow,
/// touch glow, hue, melt, ray combing, white cores, dot veil) and
/// `vespersAutoDim` are not on that list, so `/settings` wrote them to the store
/// and `LumenPreferencesScope` kept the value from the last material change: the
/// controls were live in the store and inert on the screen.
///
/// ## WHY A DEPENDENT LOOKUP IS THE FIX
///
/// `SettingsScope.of` registers with `_SettingsInherited`, whose bridge fires on
/// every [SettingsHandle.announce] — including the ten writes above. So this
/// widget rebuilds whenever any setting changes, reads the record through the
/// handle's call-through, and hands the scope a fresh [LumenPreferences].
/// `LumenPreferencesScope.updateShouldNotify` compares the record structurally,
/// so a write that did not touch the aurora still notifies no aurora widget.
///
/// **The [child] is the same instance `app.dart` built**, so this widget's
/// rebuild stops at the scope: Flutter's element update short-circuits an
/// identical child, and a hue change does not rebuild `MaterialApp`.
class _LumenPreferencesBridge extends StatelessWidget {
  const _LumenPreferencesBridge({required this.child});

  /// The app below the scope, handed through unchanged.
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
