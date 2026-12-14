import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/domain/settings_clamps.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required GetSettings getSettings,
    required UpdateSettings updateSettings,
  }) : super(const SettingsState(settings: UserSettings())) {
    _getSettings = getSettings;
    _updateSettings = updateSettings;
  }

  late final GetSettings _getSettings;
  late final UpdateSettings _updateSettings;

  UserSettings _confirmed = const UserSettings();

  Future<void> load() async {
    final Result<UserSettings> result = await _getSettings();
    switch (result) {
      case Right<Failure, UserSettings>(:final UserSettings value):
        _confirmed = _clamp(value);
        emit(
          state.copyWith(
            status: SettingsStatus.ready,
            settings: _confirmed,
            failure: null,
          ),
        );
      case Left<Failure, UserSettings>(value: final failure):
        emit(
          state.copyWith(
            status: SettingsStatus.failed,
            settings: _confirmed,
            failure: failure,
          ),
        );
    }
  }

  Future<void> setFontStep(int step) =>
      apply((UserSettings current) => current.copyWith(fontStep: step));

  Future<void> setThemeMode(AppThemeMode mode) =>
      apply((UserSettings current) => current.copyWith(themeMode: mode));

  Future<void> setLanguage(ReadingLanguage language) =>
      apply((UserSettings current) => current.copyWith(language: language));

  Future<void> setReducedMotion({required bool reduced}) =>
      apply((UserSettings current) => current.copyWith(reducedMotion: reduced));

  Future<void> setShaderEnabled({required bool enabled}) =>
      apply((UserSettings current) => current.copyWith(shaderEnabled: enabled));

  Future<void> setCurtainShape(CurtainShape shape) =>
      apply((UserSettings current) => current.copyWith(curtainShape: shape));

  Future<void> setReach(int reach) =>
      apply((UserSettings current) => current.copyWith(reach: reach));

  Future<void> setGlow(int glow) =>
      apply((UserSettings current) => current.copyWith(glow: glow));

  Future<void> setTouchGlow(int touchGlow) =>
      apply((UserSettings current) => current.copyWith(touchGlow: touchGlow));

  Future<void> setHue(int hue) =>
      apply((UserSettings current) => current.copyWith(hue: hue));

  Future<void> setMultichromeMelt({required bool melting}) => apply(
    (UserSettings current) => current.copyWith(multichromeMelt: melting),
  );

  Future<void> setRayCombing({required bool combing}) =>
      apply((UserSettings current) => current.copyWith(rayCombing: combing));

  Future<void> setWhiteCores({required bool white}) =>
      apply((UserSettings current) => current.copyWith(whiteCores: white));

  Future<void> setDotVeil({required bool veiled}) =>
      apply((UserSettings current) => current.copyWith(dotVeil: veiled));

  Future<void> setFocusDelaySec(int seconds) =>
      apply((UserSettings current) => current.copyWith(focusDelaySec: seconds));

  Future<void> setSelahLengthSec(int seconds) => apply(
    (UserSettings current) => current.copyWith(selahLengthSec: seconds),
  );

  Future<void> setBreathGuide({required bool on}) =>
      apply((UserSettings current) => current.copyWith(breathGuide: on));

  Future<void> setVespersAutoDim({required bool on}) =>
      apply((UserSettings current) => current.copyWith(vespersAutoDim: on));

  Future<void> setCalmMotion({required bool calm}) =>
      apply((UserSettings current) => current.copyWith(calmMotion: calm));

  Future<void> setHaptics({required bool on}) =>
      apply((UserSettings current) => current.copyWith(haptics: on));

  Future<void> setDaylight({required bool daylight}) => apply(
    (UserSettings current) => current.copyWith(
      themeMode: daylight ? AppThemeMode.light : AppThemeMode.dark,
    ),
  );

  Future<void> restoreDefaults() => apply(
    (UserSettings current) => current.copyWith(
      shaderEnabled: true,
      reach: 42,
      glow: 100,
      touchGlow: 55,
      curtainShape: CurtainShape.top,
      multichromeMelt: false,
      rayCombing: true,
      whiteCores: true,
      dotVeil: false,
      focusDelaySec: 4,
      selahLengthSec: 60,
      breathGuide: true,
      vespersAutoDim: true,
      veilWitnesses: false,
      showPodium: true,
      hue: 312,
    ),
  );

  Future<void> apply(UserSettings Function(UserSettings) change) async {
    final UserSettings next = _clamp(change(state.settings));
    if (next == state.settings) {
      return;
    }
    emit(state.copyWith(settings: next, failure: null));
    await _persist(next);
  }

  Future<void> _persist(UserSettings next) async {
    final Result<UserSettings> result = await _updateSettings(next);
    switch (result) {
      case Right<Failure, UserSettings>(value: final UserSettings stored):
        _confirmed = _clamp(stored);

        emit(
          state.copyWith(
            status: SettingsStatus.ready,
            settings: _confirmed,
            failure: null,
          ),
        );
      case Left<Failure, UserSettings>(value: final failure):
        emit(
          state.copyWith(
            status: SettingsStatus.failed,
            settings: _confirmed,
            failure: failure,
          ),
        );
    }
  }

  UserSettings _clamp(UserSettings settings) => settings.copyWith(
    fontStep: clampFontStep(settings.fontStep),
    reach: clampReach(settings.reach),
    glow: clampGlow(settings.glow),
    touchGlow: clampTouchGlow(settings.touchGlow),
    hue: clampHue(settings.hue),
    focusDelaySec: clampFocusDelaySec(settings.focusDelaySec),
    selahLengthSec: clampSelahLengthSec(settings.selahLengthSec),
  );
}
