library;

const double kVespersDimFactor = 0.78;

bool isVespersHour(int hour) => hour >= 21 || hour < 5;

double vespersFactor({required bool enabled, required int hour}) =>
    enabled && isVespersHour(hour) ? kVespersDimFactor : 1;
