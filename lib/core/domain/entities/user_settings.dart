import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_settings.freezed.dart';

const int kDefaultFontStep = 3;

@freezed
final class UserSettings with _$UserSettings {
  const UserSettings({
    this.themeMode = AppThemeMode.dark,
    this.fontStep = kDefaultFontStep,
    this.language,
    this.reducedMotion = false,
    this.veilWitnesses = false,
    this.showPodium = true,
    this.shaderEnabled = true,
    this.curtainShape = CurtainShape.top,
    this.reach = 42,
    this.glow = 100,
    this.touchGlow = 55,
    this.hue = 312,
    this.multichromeMelt = false,
    this.rayCombing = true,
    this.whiteCores = true,
    this.dotVeil = false,
    this.focusDelaySec = 4,
    this.selahLengthSec = 60,
    this.breathGuide = true,
    this.vespersAutoDim = true,
    this.calmMotion = false,
    this.haptics = true,
  });

  final AppThemeMode themeMode;

  final int fontStep;

  final ReadingLanguage? language;

  final bool reducedMotion;

  final bool veilWitnesses;

  final bool showPodium;

  final bool shaderEnabled;

  final CurtainShape curtainShape;

  final int reach;

  final int glow;

  final int touchGlow;

  final int hue;

  final bool multichromeMelt;

  final bool rayCombing;

  final bool whiteCores;

  final bool dotVeil;

  final int focusDelaySec;

  final int selahLengthSec;

  final bool breathGuide;

  final bool vespersAutoDim;

  final bool calmMotion;

  final bool haptics;
}
