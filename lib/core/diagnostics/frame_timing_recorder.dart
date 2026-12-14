import 'package:evangelion/core/diagnostics/frame_stats.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

final class FrameTimingRecorder {
  FrameTimingRecorder({bool? enabled, this.log = _writeToConsole})
    : enabled = enabled ?? kPerfTraceEnabled;

  static const bool kPerfTraceEnabled = bool.fromEnvironment('PERF_TRACE');

  final bool enabled;

  final void Function(String message) log;

  final List<int> _buildMicros = <int>[];

  final List<int> _rasterMicros = <int>[];

  bool _attached = false;

  bool get attached => _attached;

  FrameStats get buildStats =>
      FrameStats(label: 'build', samples: _buildMicros);

  FrameStats get rasterStats =>
      FrameStats(label: 'raster', samples: _rasterMicros);

  String get summary => '${buildStats.describe()} | ${rasterStats.describe()}';

  void addFrame({required int buildMicros, required int rasterMicros}) {
    if (!enabled) return;
    _buildMicros.add(buildMicros);
    _rasterMicros.add(rasterMicros);
  }

  void onTimings(List<FrameTiming> timings) {
    if (!enabled) return;
    for (final FrameTiming timing in timings) {
      addFrame(
        buildMicros: timing.buildDuration.inMicroseconds,
        rasterMicros: timing.rasterDuration.inMicroseconds,
      );
    }
    report();
  }

  void attach() {
    if (!enabled || _attached) return;
    _attached = true;
    SchedulerBinding.instance.addTimingsCallback(onTimings);
  }

  void report() {
    log(summary);
  }

  static void _writeToConsole(String message) {
    debugPrint(message);
  }
}
