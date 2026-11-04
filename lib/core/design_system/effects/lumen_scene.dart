import 'dart:math' as math;

import 'package:evangelion/core/design_system/effects/ambient_tick_budget.dart';
import 'package:evangelion/core/design_system/effects/lumen_canvas.dart';
import 'package:evangelion/core/design_system/effects/lumen_clock.dart';
import 'package:evangelion/core/design_system/effects/lumen_preferences.dart';
import 'package:evangelion/core/design_system/effects/lumen_uniforms.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/vespers.dart';
import 'package:flutter/widgets.dart';

const double kLumenAmbientOpen = 0.15;

const double kLumenAmbientBase = 0.9;

const double kLumenFocusDimFactor = 0.45;

const double kLumenAmbientEase = 0.06;

const double kLumenHueEase = 0.045;

const double kLumenHueSaturation = 70;

const double kLumenHueLightness = 62;

const double kLumenAutoHueRate = 8;

const double kLumenMaxFrameSeconds = 0.05;

const double kLumenWhiteCore = 0.22;

const double kLumenShapeSpike = 0.4;

const double kLumenToggleSpike = 0.4;

const double kLumenMeltSpike = 0.3;

const double kLumenDaylightSpike = 0.4;

const Offset kLumenNoPointer = Offset(-10, -10);

final class LumenScene extends ChangeNotifier implements LumenUniformSource {
  LumenScene({
    required LumenClock clock,
    LumenPreferences preferences = const LumenPreferences(),
    DateTime Function()? now,
    this.budget = const AmbientTickBudget(
      paintEveryNTick: 1,
      notifyEveryNTick: 1,
    ),
  }) : _clock = clock,
       _preferences = preferences,
       _currentHue = preferences.hue.toDouble(),
       _currentSaturation = kLumenHueSaturation,
       _currentLightness = kLumenHueLightness,
       _ambient = kLumenAmbientOpen,
       _autoHue = preferences.hue.toDouble(),
       _lastTickSeconds = clock.seconds,
       _now = now ?? DateTime.now {
    _clock.addListener(_onTick);
    pointer.addListener(_onPointerMoved);
  }

  final LumenClock _clock;

  final AmbientTickBudget budget;

  final DateTime Function() _now;

  DateTime Function() get now => _now;

  @override
  LumenClock get clock => _clock;

  LumenPreferences _preferences;

  bool _disposed = false;

  double _currentHue;

  double _currentSaturation;

  double _currentLightness;

  double _ambient;

  double _spike = 0;

  double _autoHue;

  double _lastTickSeconds;

  bool _light = false;

  bool _shaftsAllowed = true;

  final ValueNotifier<Offset> pointer = ValueNotifier<Offset>(kLumenNoPointer);

  double get currentHue => _currentHue;

  double get currentSaturation => _currentSaturation;

  double get currentLightness => _currentLightness;

  double get ambient => _ambient;

  double get spike => _spike;

  double get autoHue => _autoHue;

  LumenPreferences get preferences => _preferences;

  double get ambientTarget =>
      kLumenAmbientBase *
      brightnessFromGlow(_preferences.glow.toDouble()) *
      vespersFactor(enabled: _preferences.vespersAutoDim, hour: _now().hour) *
      (focusDimmed ? kLumenFocusDimFactor : 1);

  int _focusDimHolders = 0;

  bool get focusDimmed => _focusDimHolders > 0;

  void dimFocus() {
    _focusDimHolders++;
    notifyListeners();
  }

  void undimFocus() {
    if (_focusDimHolders <= 0) return;
    _focusDimHolders--;
    notifyListeners();
  }

  void raiseSpike(double value) {
    if (_disposed) return;
    _spike = value;
    notifyListeners();
  }

  void retarget({
    required LumenPreferences preferences,
    bool light = false,
    bool shaftsAllowed = true,
  }) {
    final LumenPreferences previous = _preferences;
    final bool wasLight = _light;
    if (preferences == previous &&
        light == wasLight &&
        shaftsAllowed == _shaftsAllowed) {
      return;
    }
    if (_disposed) return;
    _preferences = preferences;
    _light = light;
    _shaftsAllowed = shaftsAllowed;

    if (preferences.shape != previous.shape) {
      _spike = kLumenShapeSpike;
    }

    if (preferences.enabled && !previous.enabled) {
      _spike = kLumenToggleSpike;
    }
    if (preferences.melt != previous.melt) {
      if (preferences.melt) _autoHue = _currentHue;
      _spike = kLumenMeltSpike;
    }

    if (preferences.hue != previous.hue) {
      _autoHue = preferences.hue.toDouble();
    }
    if (light != wasLight) {
      _spike = kLumenDaylightSpike;
    }
    notifyListeners();
  }

  @override
  LumenUniforms tableAt(Size size) => const LumenUniforms.identity()
      .withHue(h: _currentHue, s: _currentSaturation, l: _currentLightness)
      .copyWith(
        resX: size.width,
        resY: size.height,
        time: _clock.seconds,
        shape: _shapeIndex,
        spread: spreadFromReach(_preferences.reach.toDouble()),
        rays: _preferences.rayCombing ? 1 : 0,
        pointerX: pointer.value.dx,
        pointerY: pointer.value.dy,
        pointerIntensity: ptrIntensityFromTouch(
          _preferences.touchGlow.toDouble(),
        ),
        intensity: _ambient,
        spike: _spike,
        melt: _preferences.melt ? 1 : 0,
        white: _preferences.whiteCores ? kLumenWhiteCore : 0,
        light: _light ? 1 : 0,
        dots: _preferences.dotVeil ? 1 : 0,
      );

  int get _shapeIndex {
    if (_preferences.shape == CurtainShape.shafts && !_shaftsAllowed) {
      return CurtainShape.sides.shaderIndex;
    }
    return _preferences.shape.shaderIndex;
  }

  void _onTick() {
    if (_disposed) return;
    final double now = _clock.seconds;
    final double delta = math.min(
      math.max(now - _lastTickSeconds, 0.0),
      kLumenMaxFrameSeconds,
    );
    _lastTickSeconds = now;
    _advance(delta);

    if (_paintGate.isDue()) {
      notifyListeners();
    }
  }

  late final AmbientTickGate _paintGate = budget.paintGate;

  void _advance(double delta) {
    _ambient += (ambientTarget - _ambient) * kLumenAmbientEase;

    if (_preferences.melt) {
      _autoHue = (_autoHue + delta * kLumenAutoHueRate) % 360;
    }

    final double target = _preferences.melt
        ? _autoHue
        : _preferences.hue.toDouble();
    final double arc = _shortestArc(target, _currentHue);
    _currentHue = (_currentHue + arc * kLumenHueEase + 360) % 360;
    _currentSaturation +=
        (kLumenHueSaturation - _currentSaturation) * kLumenHueEase;
    _currentLightness +=
        (kLumenHueLightness - _currentLightness) * kLumenHueEase;

    _spike = decaySpike(_spike);
  }

  double _shortestArc(double to, double from) =>
      ((to - from + 540) % 360) - 180;

  void _onPointerMoved() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;

    _clock.removeListener(_onTick);
    pointer.removeListener(_onPointerMoved);
    pointer.dispose();
    super.dispose();
  }

  @override
  String toString() =>
      'LumenScene(hue: ${_currentHue.toStringAsFixed(2)}, '
      'ambient: ${_ambient.toStringAsFixed(4)}, spike: ${_spike.toStringAsFixed(4)})';
}

Offset lumenPointerFor({required Size size, required Offset local}) {
  final double shortest = size.shortestSide;

  if (shortest <= 0 || !shortest.isFinite) return kLumenNoPointer;
  return Offset(
    (local.dx - size.width / 2) / shortest,
    (size.height / 2 - local.dy) / shortest,
  );
}
