library;

const int _verseEntranceBaseMs = 80;

const int _verseEntranceStepMs = 25;

Duration verseEntranceDelay(int index) {
  if (index < 0) {
    throw ArgumentError.value(
      index,
      'index',
      'a verse index is an ordinal, so it cannot be negative',
    );
  }
  return Duration(
    milliseconds: _verseEntranceBaseMs + _verseEntranceStepMs * index,
  );
}

List<Duration> verseEntranceSchedule({
  required int count,
  required bool immediate,
}) {
  if (count < 0) {
    throw ArgumentError.value(
      count,
      'count',
      'a verse count cannot be negative',
    );
  }
  if (immediate) {
    return List<Duration>.filled(count, Duration.zero);
  }
  return List<Duration>.generate(count, verseEntranceDelay);
}

enum VerseVisibility { inView, outOfView }

const double kVerseVisibilityThreshold = 0.6;

VerseVisibility verseVisibilityFor({
  required double verseTop,
  required double verseBottom,
  required double viewportTop,
  required double viewportBottom,
}) {
  final double height = verseBottom - verseTop;
  if (height <= 0) {
    return VerseVisibility.outOfView;
  }
  final double overlapTop = verseTop > viewportTop ? verseTop : viewportTop;
  final double overlapBottom = verseBottom < viewportBottom
      ? verseBottom
      : viewportBottom;
  final double visible = overlapBottom > overlapTop
      ? overlapBottom - overlapTop
      : 0.0;
  return visible / height >= kVerseVisibilityThreshold
      ? VerseVisibility.inView
      : VerseVisibility.outOfView;
}

enum VersePaint { out, inView, hot }

VersePaint versePaintFor({
  required VerseVisibility visibility,
  required bool hot,
  required bool entranceComplete,
}) {
  if (hot) {
    return VersePaint.hot;
  }
  if (!entranceComplete) {
    return VersePaint.out;
  }
  return switch (visibility) {
    VerseVisibility.inView => VersePaint.inView,
    VerseVisibility.outOfView => VersePaint.out,
  };
}
