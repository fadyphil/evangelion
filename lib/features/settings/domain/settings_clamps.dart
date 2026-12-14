library;

import 'package:evangelion/core/common/ranges.dart';

const int kReachMin = 18;

const int kReachMax = 110;

int clampReach(int reach) => reach.clamp(kReachMin, kReachMax);

const int kGlowMin = 40;

const int kGlowMax = 130;

int clampGlow(int glow) => glow.clamp(kGlowMin, kGlowMax);

const int kTouchGlowMin = 0;

const int kTouchGlowMax = 100;

int clampTouchGlow(int touchGlow) =>
    touchGlow.clamp(kTouchGlowMin, kTouchGlowMax);

const int kHueMin = 0;

const int kHueMax = 360;

int clampHue(int hue) => hue.clamp(kHueMin, kHueMax);

const int kFocusDelaySecMin = 2;

const int kFocusDelaySecMax = 15;

int clampFocusDelaySec(int seconds) =>
    seconds.clamp(kFocusDelaySecMin, kFocusDelaySecMax);

const int kSelahLengthSecMin = 15;

const int kSelahLengthSecMax = 120;

const int kSelahLengthSecStep = 5;

int clampSelahLengthSec(int seconds) => steppedRangeValue(
  seconds,
  kSelahLengthSecMin,
  kSelahLengthSecMax,
  kSelahLengthSecStep,
);
