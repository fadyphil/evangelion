import 'package:evangelion/app/bootstrap.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/performance_monitor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Process entry point.
///
/// One statement plus one measurement, because the content is [bootstrapApp]
/// and nothing else. This file used to hold the three bootstrap steps inline
/// and be verified by a test that read it as *text* — a `main()` with an
/// empty body passed that suite, and so did one with the three calls sitting
/// inside a string literal. The steps now live in `bootstrapApp`, where they
/// are executable, and `main_bootstrap_test.dart` proves the order by making
/// DI throw.
///
/// `runApp` is passed rather than called so `bootstrapApp` stays testable; see
/// its doc comment for why that is the seam and not a decoration.
///
/// `main` is `Future<void>` on purpose. The engine awaits it, so a DI failure
/// during bootstrap surfaces as a failed launch instead of an unhandled async
/// error with a blank frame on screen.
///
/// ## THE ONE MEASUREMENT THIS FILE OWNS
///
/// `main.dart:bootstrap` spans from the first line of `main()` to the return
/// of [bootstrapApp] — the hand-off to `runApp`. It exists so a cold start
/// can be timed without a dashboard: [PerformanceMonitor.stop] runs in a
/// `finally` so the span is recorded even when bootstrap throws, and the
/// report prints under `kDebugMode` only. Release builds pay the two clock
/// reads and nothing else; the monitor never persists or transmits anything.
/// Sub-steps are deliberately not instrumented — §4.2 of the polish plan
/// wires measurement only where evidence points, and none does yet.
Future<void> main() async {
  PerformanceMonitor.instance.measure('main.dart:bootstrap');
  try {
    await bootstrapApp(run: runApp);
  } finally {
    final stopped = PerformanceMonitor.instance.stop('main.dart:bootstrap');
    if (kDebugMode) {
      stopped.fold(
        (Failure failure) =>
            debugPrint('PerformanceMonitor: ${failure.message}'),
        (_) => debugPrint(PerformanceMonitor.instance.report()),
      );
    }
  }
}
