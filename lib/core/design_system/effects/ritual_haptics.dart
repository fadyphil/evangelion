import 'dart:async';

import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:flutter/services.dart';

void fireRitualHaptic(RitualHaptic haptic, {required bool enabled}) {
  if (!enabled) return;
  unawaited(switch (hapticImpactFor(haptic)) {
    HapticImpact.selection => HapticFeedback.selectionClick(),
    HapticImpact.light => HapticFeedback.lightImpact(),
    HapticImpact.medium => HapticFeedback.mediumImpact(),
    HapticImpact.heavy => HapticFeedback.heavyImpact(),
  });
}
