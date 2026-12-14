import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:flutter/widgets.dart';

class LumenPreferences {
  const LumenPreferences({
    this.enabled = true,
    this.shape = CurtainShape.top,
    this.reach = 42,
    this.glow = 100,
    this.touchGlow = 55,
    this.hue = 312,
    this.melt = false,
    this.rayCombing = true,
    this.whiteCores = true,
    this.dotVeil = false,
    this.vespersAutoDim = true,
  });

  factory LumenPreferences.fromSettings(UserSettings settings) =>
      LumenPreferences(
        enabled: settings.shaderEnabled,
        shape: settings.curtainShape,
        reach: settings.reach,
        glow: settings.glow,
        touchGlow: settings.touchGlow,
        hue: settings.hue,
        melt: settings.multichromeMelt,
        rayCombing: settings.rayCombing,
        whiteCores: settings.whiteCores,
        dotVeil: settings.dotVeil,
        vespersAutoDim: settings.vespersAutoDim,
      );

  final bool enabled;

  final CurtainShape shape;

  final int reach;

  final int glow;

  final int touchGlow;

  final int hue;

  final bool melt;

  final bool rayCombing;

  final bool whiteCores;

  final bool dotVeil;

  final bool vespersAutoDim;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LumenPreferences &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          shape == other.shape &&
          reach == other.reach &&
          glow == other.glow &&
          touchGlow == other.touchGlow &&
          hue == other.hue &&
          melt == other.melt &&
          rayCombing == other.rayCombing &&
          whiteCores == other.whiteCores &&
          dotVeil == other.dotVeil &&
          vespersAutoDim == other.vespersAutoDim;

  @override
  int get hashCode => Object.hash(
    enabled,
    shape,
    reach,
    glow,
    touchGlow,
    hue,
    melt,
    rayCombing,
    whiteCores,
    dotVeil,
    vespersAutoDim,
  );

  @override
  String toString() =>
      'LumenPreferences(enabled: $enabled, shape: ${shape.storedValue}, '
      'reach: $reach, glow: $glow, touchGlow: $touchGlow, hue: $hue, '
      'melt: $melt, rayCombing: $rayCombing, whiteCores: $whiteCores, '
      'dotVeil: $dotVeil, vespersAutoDim: $vespersAutoDim)';
}

class LumenPreferencesScope extends InheritedWidget {
  const LumenPreferencesScope({
    required this.preferences,
    required super.child,
    super.key,
  });

  final LumenPreferences preferences;

  static LumenPreferences? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LumenPreferencesScope>()
      ?.preferences;

  @override
  bool updateShouldNotify(LumenPreferencesScope oldWidget) =>
      oldWidget.preferences != preferences;
}
