import 'package:evangelion/app/bootstrap.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/performance_monitor.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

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
