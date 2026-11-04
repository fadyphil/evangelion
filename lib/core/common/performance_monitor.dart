import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:fpdart/fpdart.dart';

/// A monotonic clock reading in microseconds.
///
/// Microseconds rather than milliseconds so short bootstrap spans survive
/// the `Duration` round-trip without truncating to zero. The clock **must
/// be monotonic** — `DateTime.now()` is not, because it can jump backwards
/// on NTP corrections and would report a negative duration. The default is
/// a [Stopwatch], which is monotonic on every platform Dart supports.
///
/// Tests inject a scripted clock so the assertions are exact and never
/// depend on how fast the machine happens to be.
typedef PerformanceClock = int Function();

/// One completed measurement.
///
/// Immutable and value-compared, like every other data carrier in
/// `core/common/`. [duration] is the composed span between the paired
/// [PerformanceMonitor.measure] and [PerformanceMonitor.stop]; [durationMs]
/// is the same span truncated to whole milliseconds for log lines.
final class PerformanceMeasurement {
  const PerformanceMeasurement({required this.label, required this.duration});

  /// The label passed to [PerformanceMonitor.measure].
  final String label;

  /// Wall time between the paired `measure`/`stop` calls, as read by the
  /// monitor's clock.
  final Duration duration;

  /// [duration] in whole milliseconds. Truncation, not rounding — a 1999 µs
  /// measurement reports `1`, which is the honest floor for a log line.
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

/// A measurement still in flight: a label plus the clock reading captured
/// when it was opened.
final class _OpenMeasurement {
  const _OpenMeasurement({required this.label, required this.startedAtMicros});

  final String label;
  final int startedAtMicros;
}

/// In-memory, monotonic span timer for the bootstrap seam.
///
/// Pure Dart by design — no `package:flutter`, no `dart:io` — so it can be
/// read from plain unit tests and from any layer without dragging in a
/// binding. It is wired **only** at `main.dart`'s bootstrap (AGENT_CONTEXT
/// §3; `docs/plans/11-polish-phase.md` §4.2): it measures how long the
/// process takes to get from the first line of `main()` to the hand-off to
/// `runApp`, and nothing else. It is not a telemetry pipeline and never
/// will be — no persistence, no dashboards, no network.
///
/// ## WHY A STACK, AND NOT A MAP
///
/// The failure this class exists to make impossible is one measurement
/// silently absorbing another's time. `measure` pushes onto a LIFO stack
/// and [stop] only closes the measurement on top, so:
///
/// * nested measurements — `outer` spanning `inner` — compose cleanly, and
///   `inner` closes before `outer`;
/// * overlapping measurements that share a label still close
///   last-opened-first;
/// * an **out-of-order** stop (`a` while `b` is still open) is refused as a
///   typed [Failure] and corrupts nothing — `a` and `b` both remain open
///   and can still close cleanly afterwards.
///
/// ## WHY `stop` RETURNS A `Result` AND NEVER THROWS
///
/// A stop with nothing open, or against a label that is not the innermost
/// open measurement, is a *runtime* condition, not a programmer error: the
/// monitor is called from the bootstrap, where an unhandled exception would
/// kill the launch before the first frame. Both cases return
/// `Left(Failure(kind: FailureKind.unknown, ...))` with a message naming the
/// offending label, and leave the stack untouched. The one exception this
/// class throws is [measure] with a blank label — a programmer error,
/// surfaced immediately rather than recorded as a zero-length span.
///
/// ## THE SINGLETON, AND HOW TESTS AVOID IT
///
/// [instance] is the app-wide monitor used by `main.dart`. Tests construct
/// their own isolated monitors with a scripted [PerformanceClock]; nothing
/// they do can leak into [instance] or into another test.
final class PerformanceMonitor {
  /// Creates an isolated monitor.
  ///
  /// [clock] defaults to a monotonic [Stopwatch] shared by every default
  /// instance. Pass a scripted clock in tests; production code should use
  /// [instance].
  PerformanceMonitor({PerformanceClock? clock})
    : _clock = clock ?? _defaultClock;

  /// The app-wide monitor. `main.dart` is the only production call site.
  static final PerformanceMonitor instance = PerformanceMonitor();

  static final Stopwatch _sharedStopwatch = Stopwatch()..start();

  static int _defaultClock() => _sharedStopwatch.elapsedMicroseconds;

  final PerformanceClock _clock;
  final List<_OpenMeasurement> _open = <_OpenMeasurement>[];
  final List<PerformanceMeasurement> _results = <PerformanceMeasurement>[];

  /// Opens a measurement for [label].
  ///
  /// Pushed onto the open-measurement stack; close it with [stop] using the
  /// same [label]. Throws [ArgumentError] if [label] is empty or all
  /// whitespace — a blank label could never be reported, so it is refused
  /// at the call site instead of recorded as an unplaceable row.
  void measure(String label) {
    if (label.trim().isEmpty) {
      throw ArgumentError.value(label, 'label', 'must not be empty');
    }
    _open.add(_OpenMeasurement(label: label, startedAtMicros: _clock()));
  }

  /// Closes the innermost open measurement and records it.
  ///
  /// Returns `Right` carrying the completed [PerformanceMeasurement], or
  /// `Left` carrying a [Failure] — never throws:
  ///
  /// * nothing is open → `Failure(kind: FailureKind.unknown)` naming [label];
  /// * the innermost open measurement has a different label → same shape,
  ///   and **both** measurements remain open.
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

  /// The completed measurements, in completion order, as an unmodifiable
  /// list.
  ///
  /// Unmodifiable on purpose: this is a reporting view, and a caller that
  /// could append to it could forge rows the monitor never measured.
  List<PerformanceMeasurement> get results =>
      List<PerformanceMeasurement>.unmodifiable(_results);

  /// Renders the completed measurements as one multi-line string for a
  /// debug log.
  ///
  /// Pure string composition — this class never prints. `main.dart` emits
  /// the returned string under `kDebugMode`, which keeps the Flutter import
  /// out of this file and the log out of release builds.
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
