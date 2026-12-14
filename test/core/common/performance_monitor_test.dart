import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/performance_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

/// A scripted monotonic clock in microseconds.
///
/// Every test here drives time by hand so the assertions are exact and no
/// test depends on how fast the machine happens to be. The monitor under
/// test is built per-test, never the shared [PerformanceMonitor.instance],
/// so no test can leak state into another.
final class _FakeClock {
  int _nowMicros = 0;

  int call() => _nowMicros;

  void advance(Duration by) => _nowMicros += by.inMicroseconds;
}

PerformanceMonitor _monitor(_FakeClock clock) =>
    PerformanceMonitor(clock: clock.call);

void main() {
  group('measure/stop lifecycle', () {
    test('stop after measure composes a duration from the monotonic clock', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('main.dart:bootstrap');
      clock.advance(const Duration(milliseconds: 1500));
      final result = monitor.stop('main.dart:bootstrap');

      expect(result.isRight(), isTrue);
      final measurement = result.fold(
        (Failure f) => fail('expected a Right, got $f'),
        (PerformanceMeasurement m) => m,
      );
      expect(measurement.label, 'main.dart:bootstrap');
      expect(measurement.duration, const Duration(milliseconds: 1500));
      expect(measurement.durationMs, 1500);
    });

    test('results is empty before the first stop and appends in completion '
        'order', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      expect(monitor.results, isEmpty);

      monitor.measure('outer');
      clock.advance(const Duration(milliseconds: 100));
      monitor.measure('inner');
      clock.advance(const Duration(milliseconds: 40));
      monitor.stop('inner');
      clock.advance(const Duration(milliseconds: 60));
      monitor.stop('outer');

      expect(
        monitor.results.map((PerformanceMeasurement m) => m.label),
        <String>['inner', 'outer'],
      );
    });

    test('measure with an empty label is a programmer error, not a silent '
        'no-op', () {
      final monitor = _monitor(_FakeClock());

      expect(() => monitor.measure(''), throwsArgumentError);
      expect(() => monitor.measure('   '), throwsArgumentError);
    });
  });

  group('stack semantics', () {
    test('nested calls do not corrupt each other: inner completes inside '
        'outer and both durations are exact', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('outer');
      clock.advance(const Duration(milliseconds: 1000));
      monitor.measure('inner');
      clock.advance(const Duration(milliseconds: 500));
      final inner = monitor.stop('inner');
      clock.advance(const Duration(milliseconds: 1500));
      final outer = monitor.stop('outer');

      expect(
        inner.fold((_) => null, (PerformanceMeasurement m) => m.duration),
        const Duration(milliseconds: 500),
      );
      expect(
        outer.fold((_) => null, (PerformanceMeasurement m) => m.duration),
        const Duration(milliseconds: 3000),
      );
    });

    test('overlapping calls with the same label close last-opened-first', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('x');
      clock.advance(const Duration(milliseconds: 100));
      monitor.measure('x');
      clock.advance(const Duration(milliseconds: 30));
      final first = monitor.stop('x');
      clock.advance(const Duration(milliseconds: 20));
      final second = monitor.stop('x');

      expect(
        first.fold((_) => null, (PerformanceMeasurement m) => m.duration),
        const Duration(milliseconds: 30),
      );
      expect(
        second.fold((_) => null, (PerformanceMeasurement m) => m.duration),
        const Duration(milliseconds: 150),
      );
    });

    test('an out-of-order stop is a typed Failure and corrupts nothing', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('a');
      clock.advance(const Duration(milliseconds: 10));
      monitor.measure('b');
      clock.advance(const Duration(milliseconds: 10));

      final refused = monitor.stop('a');

      expect(refused.isLeft(), isTrue);
      final failure = refused.fold(
        (Failure f) => f,
        (PerformanceMeasurement _) => fail('expected a Left'),
      );
      expect(failure.kind, FailureKind.unknown);
      expect(failure.message, contains('a'));
      expect(
        monitor.results,
        isEmpty,
        reason: 'a refused stop records nothing',
      );

      // Both measurements are still open and close cleanly afterwards.
      expect(monitor.stop('b').isRight(), isTrue);
      expect(monitor.stop('a').isRight(), isTrue);
      expect(monitor.results, hasLength(2));
    });
  });

  group('unknown or misplaced stops', () {
    test('stop with nothing open is a typed Failure, never an exception', () {
      final monitor = _monitor(_FakeClock());

      final result = monitor.stop('nobody');

      expect(result.isLeft(), isTrue);
      final failure = result.fold(
        (Failure f) => f,
        (PerformanceMeasurement _) => fail('expected a Left'),
      );
      expect(failure.kind, FailureKind.unknown);
      expect(failure.message, contains('nobody'));
      expect(monitor.results, isEmpty);
    });

    test('stop of a label that is open but not on top is a typed Failure', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('a');
      clock.advance(const Duration(milliseconds: 10));
      monitor.measure('b');

      final refused = monitor.stop('a');

      expect(refused.isLeft(), isTrue);
      expect(monitor.results, isEmpty);
    });

    test('stop of an unknown label while another measurement is open is a '
        'typed Failure', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('a');
      clock.advance(const Duration(milliseconds: 10));

      final refused = monitor.stop('zzz');

      expect(refused.isLeft(), isTrue);
      expect(
        monitor.stop('a').isRight(),
        isTrue,
        reason: 'the refused stop must not consume the open measurement',
      );
    });
  });

  group('reporting', () {
    test('results is a read-only view of the completed measurements', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('a');
      clock.advance(const Duration(milliseconds: 5));
      monitor.stop('a');

      expect(
        () => monitor.results.add(
          const PerformanceMeasurement(
            label: 'forged',
            duration: Duration.zero,
          ),
        ),
        throwsUnsupportedError,
      );
      expect(monitor.results, hasLength(1));
    });

    test('report renders every completed measurement for a debug log', () {
      final clock = _FakeClock();
      final monitor = _monitor(clock);

      monitor.measure('boot');
      clock.advance(const Duration(milliseconds: 250));
      monitor.stop('boot');

      final report = monitor.report();

      expect(report, contains('boot'));
      expect(report, contains('250'));
    });

    test('report with nothing recorded says so instead of printing an empty '
        'string', () {
      final monitor = _monitor(_FakeClock());

      expect(monitor.report(), contains('no measurements'));
    });

    test('a measurement compares equal by value, not by identity', () {
      final clockA = _FakeClock();
      final clockB = _FakeClock();
      final first = _monitor(clockA);
      final second = _monitor(clockB);

      first.measure('a');
      second.measure('a');
      clockA.advance(const Duration(milliseconds: 7));
      clockB.advance(const Duration(milliseconds: 7));

      final a = first
          .stop('a')
          .fold(
            (Failure f) => fail('expected a Right, got $f'),
            (PerformanceMeasurement m) => m,
          );
      final b = second
          .stop('a')
          .fold(
            (Failure f) => fail('expected a Right, got $f'),
            (PerformanceMeasurement m) => m,
          );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  test('PerformanceMonitor.instance is the shared app-wide monitor', () {
    expect(
      identical(PerformanceMonitor.instance, PerformanceMonitor.instance),
      isTrue,
    );
  });
}
