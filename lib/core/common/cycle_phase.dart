library;

double cycleProgress({required Duration elapsed, required Duration cycle}) {
  final int cycleMicroseconds = cycle.inMicroseconds;
  if (cycleMicroseconds <= 0) return 0;
  final int elapsedMicroseconds = elapsed.inMicroseconds;
  if (elapsedMicroseconds <= 0) return 0;
  return (elapsedMicroseconds % cycleMicroseconds) / cycleMicroseconds;
}

double halfCycleProgress(double cycleProgress) {
  final double t = cycleProgress < 0
      ? 0
      : cycleProgress > 1
      ? 1
      : cycleProgress;
  return t <= 0.5 ? t * 2 : (1 - t) * 2;
}
