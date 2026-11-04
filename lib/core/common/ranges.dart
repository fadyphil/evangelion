library;

int clampRangeValue(int value, int min, int max) {
  assert(min <= max, 'a range needs min <= max, got $min…$max');
  if (max < min) return min;
  return value.clamp(min, max);
}

int steppedRangeValue(int value, int min, int max, int step) {
  final int clamped = clampRangeValue(value, min, max);
  if (step <= 1) return clamped;
  final int offset = (((clamped - min) / step).round()) * step;
  return (min + offset).clamp(min, max);
}

int valueForOffset({
  required double dx,
  required double travel,
  required int min,
  required int max,
  required int step,
}) {
  final double fraction = travel <= 0 ? 0 : (dx / travel).clamp(0.0, 1.0);
  final int span = max - min;
  final int raw = span == 0 ? min : min + (fraction * span).round();
  return steppedRangeValue(raw, min, max, step);
}

double offsetForValue({
  required int value,
  required int min,
  required int max,
  required double travel,
}) {
  final int span = max - min;
  if (span == 0 || travel <= 0) return 0;
  final double fraction = (clampRangeValue(value, min, max) - min) / span;
  return fraction * travel;
}
