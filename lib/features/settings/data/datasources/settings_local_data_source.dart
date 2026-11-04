import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class SettingsLocalDataSource {
  SettingsLocalDataSource();

  SettingsLocalDataSource.over(Future<SharedPreferences> preferences)
    : _store = preferences;

  Future<SharedPreferences>? _store;

  UserSettings? _lastWritten;

  Future<UserSettings> read() async {
    final SharedPreferences preferences = await _preferences;

    const UserSettings defaults = UserSettings();
    return UserSettings(
      themeMode:
          AppThemeMode.fromStored(
            _stringAt(preferences, kThemeModeKey) ?? '',
          ) ??
          defaults.themeMode,
      fontStep: _intAt(preferences, kFontStepKey) ?? defaults.fontStep,
      language: ReadingLanguage.fromCode(
        _stringAt(preferences, kLanguageKey) ?? '',
      ),
      reducedMotion:
          _boolAt(preferences, kReducedMotionKey) ?? defaults.reducedMotion,
      veilWitnesses:
          _boolAt(preferences, kVeilWitnessesKey) ?? defaults.veilWitnesses,
      showPodium: _boolAt(preferences, kShowPodiumKey) ?? defaults.showPodium,

      shaderEnabled:
          _boolAt(preferences, kShaderEnabledKey) ?? defaults.shaderEnabled,
      curtainShape:
          CurtainShape.fromStored(
            _stringAt(preferences, kCurtainShapeKey) ?? '',
          ) ??
          defaults.curtainShape,
      reach: _intAt(preferences, kReachKey) ?? defaults.reach,
      glow: _intAt(preferences, kGlowKey) ?? defaults.glow,
      touchGlow: _intAt(preferences, kTouchGlowKey) ?? defaults.touchGlow,
      hue: _intAt(preferences, kHueKey) ?? defaults.hue,
      multichromeMelt:
          _boolAt(preferences, kMultichromeMeltKey) ?? defaults.multichromeMelt,
      rayCombing: _boolAt(preferences, kRayCombingKey) ?? defaults.rayCombing,
      whiteCores: _boolAt(preferences, kWhiteCoresKey) ?? defaults.whiteCores,
      dotVeil: _boolAt(preferences, kDotVeilKey) ?? defaults.dotVeil,
      focusDelaySec:
          _intAt(preferences, kFocusDelaySecKey) ?? defaults.focusDelaySec,
      selahLengthSec:
          _intAt(preferences, kSelahLengthSecKey) ?? defaults.selahLengthSec,
      breathGuide:
          _boolAt(preferences, kBreathGuideKey) ?? defaults.breathGuide,
      vespersAutoDim:
          _boolAt(preferences, kVespersAutoDimKey) ?? defaults.vespersAutoDim,
      calmMotion: _boolAt(preferences, kCalmMotionKey) ?? defaults.calmMotion,
      haptics: _boolAt(preferences, kHapticsKey) ?? defaults.haptics,
    );
  }

  static String? _stringAt(SharedPreferences preferences, String key) {
    final Object? raw = preferences.get(key);
    return raw is String ? raw : null;
  }

  static int? _intAt(SharedPreferences preferences, String key) {
    final Object? raw = preferences.get(key);
    return raw is int ? raw : null;
  }

  static bool? _boolAt(SharedPreferences preferences, String key) {
    final Object? raw = preferences.get(key);
    return raw is bool ? raw : null;
  }

  Future<void> write(UserSettings settings) async {
    final UserSettings? previous = _lastWritten;

    _lastWritten = settings;

    try {
      final SharedPreferences preferences = await _preferences;
      if (previous == null || previous.themeMode != settings.themeMode) {
        await preferences.setString(
          kThemeModeKey,
          settings.themeMode.storedValue,
        );
      }
      if (previous == null || previous.fontStep != settings.fontStep) {
        await preferences.setInt(kFontStepKey, settings.fontStep);
      }
      if (previous == null || previous.language != settings.language) {
        if (settings.language case final ReadingLanguage language) {
          await preferences.setString(kLanguageKey, language.code);
        } else {
          await preferences.remove(kLanguageKey);
        }
      }
      if (previous == null ||
          previous.reducedMotion != settings.reducedMotion) {
        await preferences.setBool(kReducedMotionKey, settings.reducedMotion);
      }
      if (previous == null ||
          previous.veilWitnesses != settings.veilWitnesses) {
        await preferences.setBool(kVeilWitnessesKey, settings.veilWitnesses);
      }
      if (previous == null || previous.showPodium != settings.showPodium) {
        await preferences.setBool(kShowPodiumKey, settings.showPodium);
      }

      if (previous == null ||
          previous.shaderEnabled != settings.shaderEnabled) {
        await preferences.setBool(kShaderEnabledKey, settings.shaderEnabled);
      }
      if (previous == null || previous.curtainShape != settings.curtainShape) {
        await preferences.setString(
          kCurtainShapeKey,
          settings.curtainShape.storedValue,
        );
      }
      if (previous == null || previous.reach != settings.reach) {
        await preferences.setInt(kReachKey, settings.reach);
      }
      if (previous == null || previous.glow != settings.glow) {
        await preferences.setInt(kGlowKey, settings.glow);
      }
      if (previous == null || previous.touchGlow != settings.touchGlow) {
        await preferences.setInt(kTouchGlowKey, settings.touchGlow);
      }
      if (previous == null || previous.hue != settings.hue) {
        await preferences.setInt(kHueKey, settings.hue);
      }
      if (previous == null ||
          previous.multichromeMelt != settings.multichromeMelt) {
        await preferences.setBool(
          kMultichromeMeltKey,
          settings.multichromeMelt,
        );
      }
      if (previous == null || previous.rayCombing != settings.rayCombing) {
        await preferences.setBool(kRayCombingKey, settings.rayCombing);
      }
      if (previous == null || previous.whiteCores != settings.whiteCores) {
        await preferences.setBool(kWhiteCoresKey, settings.whiteCores);
      }
      if (previous == null || previous.dotVeil != settings.dotVeil) {
        await preferences.setBool(kDotVeilKey, settings.dotVeil);
      }
      if (previous == null ||
          previous.focusDelaySec != settings.focusDelaySec) {
        await preferences.setInt(kFocusDelaySecKey, settings.focusDelaySec);
      }
      if (previous == null ||
          previous.selahLengthSec != settings.selahLengthSec) {
        await preferences.setInt(kSelahLengthSecKey, settings.selahLengthSec);
      }
      if (previous == null || previous.breathGuide != settings.breathGuide) {
        await preferences.setBool(kBreathGuideKey, settings.breathGuide);
      }
      if (previous == null ||
          previous.vespersAutoDim != settings.vespersAutoDim) {
        await preferences.setBool(kVespersAutoDimKey, settings.vespersAutoDim);
      }
      if (previous == null || previous.calmMotion != settings.calmMotion) {
        await preferences.setBool(kCalmMotionKey, settings.calmMotion);
      }
      if (previous == null || previous.haptics != settings.haptics) {
        await preferences.setBool(kHapticsKey, settings.haptics);
      }
    } on Object {
      _lastWritten = null;
      rethrow;
    }
  }

  Future<SharedPreferences> get _preferences =>
      _store ??= SharedPreferences.getInstance();

  void resetForTest() {
    _store = null;
    _lastWritten = null;
  }
}

const String kThemeModeKey = 'eva.theme_mode';

const String kFontStepKey = 'eva.font_step';

const String kLanguageKey = 'eva.language';

const String kReducedMotionKey = 'eva.reduced_motion';

const String kVeilWitnessesKey = 'eva.communion.veil_witnesses';

const String kShowPodiumKey = 'eva.communion.show_podium';

const String kShaderEnabledKey = 'eva.shader.enabled';

const String kCurtainShapeKey = 'eva.shader.shape';

const String kReachKey = 'eva.shader.reach';

const String kGlowKey = 'eva.shader.glow';

const String kTouchGlowKey = 'eva.shader.touch_glow';

const String kHueKey = 'eva.shader.hue';

const String kMultichromeMeltKey = 'eva.shader.melt';

const String kRayCombingKey = 'eva.shader.rays';

const String kWhiteCoresKey = 'eva.shader.white';

const String kDotVeilKey = 'eva.shader.dots';

const String kFocusDelaySecKey = 'eva.ritual.focus_delay';

const String kSelahLengthSecKey = 'eva.ritual.selah_length';

const String kBreathGuideKey = 'eva.ritual.breath';

const String kVespersAutoDimKey = 'eva.ritual.vespers';

const String kCalmMotionKey = 'eva.ritual.calm';

const String kHapticsKey = 'eva.ritual.haptics';
