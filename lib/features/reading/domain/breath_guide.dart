library;

import 'package:evangelion/core/common/cycle_phase.dart';

const Duration kBreathCycle = Duration(seconds: 8);

const double kBreathScaleMin = 0.25;

const double kBreathScaleMax = 1;

const double kBreathOpacityMin = 0.25;

const double kBreathOpacityMax = 0.6;

const BreathPhase kBreathRest = BreathPhase(scale: 1, opacity: 1);

final class BreathPhase {

  const BreathPhase({required this.scale, required this.opacity});
  final double scale;

  final double opacity;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BreathPhase &&
          runtimeType == other.runtimeType &&
          scale == other.scale &&
          opacity == other.opacity;

  @override
  int get hashCode => Object.hash(scale, opacity);

  @override
  String toString() => 'BreathPhase(scale: $scale, opacity: $opacity)';
}

BreathPhase breathPhaseAt(double progress) {
  final double eased = progress < 0
      ? 0
      : progress > 1
      ? 1
      : progress;
  return BreathPhase(
    scale: kBreathScaleMin + (kBreathScaleMax - kBreathScaleMin) * eased,
    opacity:
        kBreathOpacityMin + (kBreathOpacityMax - kBreathOpacityMin) * eased,
  );
}

double breathHalfProgressAt(Duration elapsed) =>
    halfCycleProgress(cycleProgress(elapsed: elapsed, cycle: kBreathCycle));
