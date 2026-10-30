import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/widgets.dart' show AnimationController;

abstract class LumenClock extends ChangeNotifier {
  LumenClock();

  double get seconds;

  factory LumenClock.fixed(double seconds) = FixedLumenClock;
}

final class FixedLumenClock extends LumenClock {
  FixedLumenClock(this.seconds);

  @override
  final double seconds;

  @override
  String toString() => 'FixedLumenClock($seconds s)';
}

final class TickedLumenClock extends LumenClock {
  TickedLumenClock({required this.ticker}) {
    ticker.addListener(_onTick);
  }

  final AnimationController ticker;

  double _offsetSeconds = 0;

  double _lastRawSeconds = 0;

  bool _reducedMotion = false;

  bool get reducedMotion => _reducedMotion;

  void setReducedMotion({required bool reducedMotion}) {
    if (_reducedMotion == reducedMotion) return;
    _reducedMotion = reducedMotion;
    notifyListeners();
  }

  void _noteRaw(double raw) {
    if (raw < _lastRawSeconds) {
      _offsetSeconds += _lastRawSeconds;
    }
    _lastRawSeconds = raw;
  }

  @override
  double get seconds {
    if (_reducedMotion) return 0;
    final double raw = rawElapsedSeconds;
    _noteRaw(raw);
    return _offsetSeconds + raw;
  }

  double get rawElapsedSeconds {
    final Duration? elapsed = ticker.lastElapsedDuration;
    if (elapsed == null) return 0;
    return elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  }

  void _onTick() {
    _noteRaw(rawElapsedSeconds);
    notifyListeners();
  }

  @override
  void dispose() {
    ticker.removeListener(_onTick);
    super.dispose();
  }

  @override
  String toString() =>
      'TickedLumenClock(seconds: $seconds, raw: '
      '${rawElapsedSeconds}s, offset: ${_offsetSeconds}s, '
      'reducedMotion: $_reducedMotion)';
}
