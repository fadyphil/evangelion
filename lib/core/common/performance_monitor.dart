import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:fpdart/fpdart.dart';

typedef PerformanceClock = int Function();

final class PerformanceMeasurement {
  const PerformanceMeasurement({required this.label, required this.duration});

  final String label;

  final Duration duration;

  int get durationMs => duration.inMilliseconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PerformanceMeasurement &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          duration == other.duration;

  @override
  int get hashCode => Object.hash(label, duration);

  @override
  String toString() =>
      'PerformanceMeasurement(label: $label, '
      'duration: $duration)';
}

final class _OpenMeasurement {
  const _OpenMeasurement({required this.label, required this.startedAtMicros});

  final String label;
  final int startedAtMicros;
}

final class PerformanceMonitor {
  PerformanceMonitor({PerformanceClock? clock})
    : _clock = clock ?? _defaultClock;

  static final PerformanceMonitor instance = PerformanceMonitor();

  static final Stopwatch _sharedStopwatch = Stopwatch()..start();

  static int _defaultClock() => _sharedStopwatch.elapsedMicroseconds;

  final PerformanceClock _clock;
  final List<_OpenMeasurement> _open = <_OpenMeasurement>[];
  final List<PerformanceMeasurement> _results = <PerformanceMeasurement>[];

  void measure(String label) {
    if (label.trim().isEmpty) {
      throw ArgumentError.value(label, 'label', 'must not be empty');
    }
    _open.add(_OpenMeasurement(label: label, startedAtMicros: _clock()));
  }

  Result<PerformanceMeasurement> stop(String label) {
    if (_open.isEmpty) {
      return Left<Failure, PerformanceMeasurement>(
        Failure(
          kind: FailureKind.unknown,
          message:
              'PerformanceMonitor: stop("$label") called with no '
              'measurement open',
        ),
      );
    }
    final innermost = _open.last;
    if (innermost.label != label) {
      return Left<Failure, PerformanceMeasurement>(
        Failure(
          kind: FailureKind.unknown,
          message:
              'PerformanceMonitor: stop("$label") is out of order; '
              '"${innermost.label}" is still open',
        ),
      );
    }
    _open.removeLast();
    final elapsed = _clock() - innermost.startedAtMicros;
    final measurement = PerformanceMeasurement(
      label: label,
      duration: Duration(microseconds: elapsed),
    );
    _results.add(measurement);
    return Right<Failure, PerformanceMeasurement>(measurement);
  }

  List<PerformanceMeasurement> get results =>
      List<PerformanceMeasurement>.unmodifiable(_results);

  String report() {
    if (_results.isEmpty) {
      return 'PerformanceMonitor: no measurements recorded';
    }
    final buffer = StringBuffer(
      'PerformanceMonitor — ${_results.length} measurement(s)',
    );
    for (final measurement in _results) {
      buffer
        ..writeln()
        ..write('  ${measurement.label}: ${measurement.durationMs} ms');
    }
    return buffer.toString();
  }
}
