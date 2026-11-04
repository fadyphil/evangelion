library;

enum RitualHaptic {
  dockTap,

  fontStep,

  bookmark,

  verseSelected,

  quizOpened,

  daylightToggled,

  hapticsEnabled,

  streakOpened,

  selahStarted,

  answerCorrect,

  selahCompleted,

  answerWrong,

  resultsShown,
}

enum HapticImpact { selection, light, medium, heavy }

List<int> hapticPatternFor(RitualHaptic haptic) => switch (haptic) {
  RitualHaptic.dockTap => const <int>[10],
  RitualHaptic.fontStep => const <int>[10],
  RitualHaptic.bookmark => const <int>[12],
  RitualHaptic.verseSelected => const <int>[12],
  RitualHaptic.quizOpened => const <int>[15],
  RitualHaptic.daylightToggled => const <int>[15],
  RitualHaptic.hapticsEnabled => const <int>[15],
  RitualHaptic.streakOpened => const <int>[20],
  RitualHaptic.selahStarted => const <int>[20],
  RitualHaptic.answerCorrect => const <int>[30],
  RitualHaptic.selahCompleted => const <int>[30, 40, 30],
  RitualHaptic.answerWrong => const <int>[40, 60, 40],
  RitualHaptic.resultsShown => const <int>[30, 40, 30],
};

HapticImpact hapticImpactFor(RitualHaptic haptic) {
  final List<int> pattern = hapticPatternFor(haptic);
  int peak = 0;
  for (final int milliseconds in pattern) {
    if (milliseconds > peak) peak = milliseconds;
  }
  return switch (peak) {
    <= 12 => HapticImpact.selection,
    <= 25 => HapticImpact.light,
    <= 35 => HapticImpact.medium,
    _ => HapticImpact.heavy,
  };
}
