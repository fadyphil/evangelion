import 'dart:math' as math;

enum UniformSlot {
  uResX('u_res'),

  uResY('u_res'),

  uTime('u_time'),

  uHueX('u_hue'),

  uHueY('u_hue'),

  uHueZ('u_hue'),

  uHue2X('u_hue2'),

  uHue2Y('u_hue2'),

  uHue2Z('u_hue2'),

  uHue3X('u_hue3'),

  uHue3Y('u_hue3'),

  uHue3Z('u_hue3'),

  uInt('u_int'),

  uStr('u_str'),

  uSpike('u_spike'),

  uSpread('u_spread'),

  uShape('u_shape'),

  uMelt('u_melt'),

  uDots('u_dots'),

  uWhite('u_white'),

  uLight('u_light'),

  uPtrX('u_ptr'),

  uPtrY('u_ptr'),

  uPtrI('u_ptrI');

  const UniformSlot(this.uniform);

  final String uniform;
}

class HslRgb {
  const HslRgb({required this.r, required this.g, required this.b});

  final double r;

  final double g;

  final double b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HslRgb &&
          runtimeType == other.runtimeType &&
          r == other.r &&
          g == other.g &&
          b == other.b;

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() =>
      'HslRgb(${r.toStringAsFixed(6)}, '
      '${g.toStringAsFixed(6)}, ${b.toStringAsFixed(6)})';
}

HslRgb hslToRgb({required double h, required double s, required double l}) {
  final double sat = s / 100;
  final double lum = l / 100;
  double k(double n) => (n + h / 30) % 12;
  final double a = sat * math.min(lum, 1 - lum);
  double f(double n) =>
      lum - a * math.max(-1, math.min(k(n) - 3, math.min(9 - k(n), 1)));
  return HslRgb(r: f(0), g: f(8), b: f(4));
}

double spreadFromReach(double slider) => slider / 100;

double brightnessFromGlow(double slider) => slider / 100;

double ptrIntensityFromTouch(double slider) => (slider / 100) * 0.6;

double decaySpike(double spike) => spike * 0.92;

double _hue2Degrees(double h) => (h + 38) % 360;

double _hue3Degrees(double h) => (h - 42 + 360) % 360;

double _hue2Lightness(double l) => math.min(l + 6, 88);

class LumenUniforms {
  const LumenUniforms({
    this.resX = 0,
    this.resY = 0,
    this.time = 0,
    this.shape = 0,
    this.spread = 0,
    this.rays = 0,
    this.pointerX = 0,
    this.pointerY = 0,
    this.pointerIntensity = 0,
    this.intensity = 0,
    this.spike = 0,
    this.hue = const HslRgb(r: 0, g: 0, b: 0),
    this.hue2 = const HslRgb(r: 0, g: 0, b: 0),
    this.hue3 = const HslRgb(r: 0, g: 0, b: 0),
    this.melt = 0,
    this.white = 0,
    this.light = 0,
    this.dots = 0,
  }) : assert(shape >= 0 && shape < 4, 'u_shape has four values, got $shape');

  const LumenUniforms.identity() : this();

  final double resX;

  final double resY;

  final double time;

  final int shape;

  final double spread;

  final double rays;

  final double pointerX;

  final double pointerY;

  final double pointerIntensity;

  final double intensity;

  final double spike;

  final HslRgb hue;

  final HslRgb hue2;

  final HslRgb hue3;

  final double melt;

  final double white;

  final double light;

  final double dots;

  int slot(UniformSlot slot) => slot.index;

  LumenUniforms copyWith({
    double? resX,
    double? resY,
    double? time,
    int? shape,
    double? spread,
    double? rays,
    double? pointerX,
    double? pointerY,
    double? pointerIntensity,
    double? intensity,
    double? spike,
    double? melt,
    double? white,
    double? light,
    double? dots,
  }) => LumenUniforms(
    resX: resX ?? this.resX,
    resY: resY ?? this.resY,
    time: time ?? this.time,
    shape: shape ?? this.shape,
    spread: spread ?? this.spread,
    rays: rays ?? this.rays,
    pointerX: pointerX ?? this.pointerX,
    pointerY: pointerY ?? this.pointerY,
    pointerIntensity: pointerIntensity ?? this.pointerIntensity,
    intensity: intensity ?? this.intensity,
    spike: spike ?? this.spike,
    hue: hue,
    hue2: hue2,
    hue3: hue3,
    melt: melt ?? this.melt,
    white: white ?? this.white,
    light: light ?? this.light,
    dots: dots ?? this.dots,
  );

  LumenUniforms withHue({
    required double h,
    required double s,
    required double l,
  }) => LumenUniforms(
    resX: resX,
    resY: resY,
    time: time,
    shape: shape,
    spread: spread,
    rays: rays,
    pointerX: pointerX,
    pointerY: pointerY,
    pointerIntensity: pointerIntensity,
    intensity: intensity,
    spike: spike,
    hue: hslToRgb(h: h, s: s, l: l),
    hue2: hslToRgb(h: _hue2Degrees(h), s: s, l: _hue2Lightness(l)),
    hue3: hslToRgb(h: _hue3Degrees(h), s: s, l: l),
    melt: melt,
    white: white,
    light: light,
    dots: dots,
  );

  LumenUniforms setTargetHue({
    required double h,
    required double s,
    required double l,
    double? spike,
  }) {
    final LumenUniforms retargeted = withHue(h: h, s: s, l: l);
    return spike == null ? retargeted : retargeted.copyWith(spike: spike);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LumenUniforms &&
          runtimeType == other.runtimeType &&
          resX == other.resX &&
          resY == other.resY &&
          time == other.time &&
          shape == other.shape &&
          spread == other.spread &&
          rays == other.rays &&
          pointerX == other.pointerX &&
          pointerY == other.pointerY &&
          pointerIntensity == other.pointerIntensity &&
          intensity == other.intensity &&
          spike == other.spike &&
          hue == other.hue &&
          hue2 == other.hue2 &&
          hue3 == other.hue3 &&
          melt == other.melt &&
          white == other.white &&
          light == other.light &&
          dots == other.dots;

  @override
  int get hashCode => Object.hash(
    resX,
    resY,
    time,
    shape,
    spread,
    rays,
    pointerX,
    pointerY,
    pointerIntensity,
    intensity,
    spike,
    hue,
    hue2,
    hue3,
    melt,
    white,
    light,
    dots,
  );

  @override
  String toString() =>
      'LumenUniforms(resX: $resX, resY: $resY, time: $time, shape: $shape, '
      'spread: $spread, rays: $rays, pointerX: $pointerX, '
      'pointerY: $pointerY, pointerIntensity: $pointerIntensity, '
      'intensity: $intensity, spike: $spike, hue: $hue, hue2: $hue2, '
      'hue3: $hue3, melt: $melt, white: $white, light: $light, dots: $dots)';
}
