import 'dart:ui' as ui;

final class AmbientTickBudget {
  const AmbientTickBudget({
    required this.paintEveryNTick,
    required this.notifyEveryNTick,
  });

  static AmbientTickBudget resolve({required double displayRefreshRate}) {
    if (!displayRefreshRate.isFinite || displayRefreshRate <= 0) {
      return const AmbientTickBudget(paintEveryNTick: 2, notifyEveryNTick: 3);
    }
    return AmbientTickBudget(
      paintEveryNTick: _divisorFor(displayRefreshRate, targetHz: 30),
      notifyEveryNTick: _divisorFor(displayRefreshRate, targetHz: 20),
    );
  }

  static int _divisorFor(
    double displayRefreshRate, {
    required double targetHz,
  }) {
    final double divisor = displayRefreshRate / targetHz;
    if (!divisor.isFinite || divisor < 1) return 1;
    return divisor.round().clamp(1, 1000);
  }

  final int paintEveryNTick;

  final int notifyEveryNTick;

  static AmbientTickBudget resolveForPlatform() {
    final Iterable<ui.Display> displays =
        ui.PlatformDispatcher.instance.displays;
    if (displays.isEmpty) {
      return const AmbientTickBudget(paintEveryNTick: 2, notifyEveryNTick: 3);
    }
    return resolve(displayRefreshRate: displays.first.refreshRate);
  }

  AmbientTickGate get paintGate => AmbientTickGate(paintEveryNTick);

  AmbientTickGate get notifyGate => AmbientTickGate(notifyEveryNTick);

  @override
  String toString() =>
      'AmbientTickBudget(paint: every $paintEveryNTick frame(s), '
      'notify: every $notifyEveryNTick frame(s))';
}

final class AmbientTickGate {
  AmbientTickGate(this.everyNthFrame)
    : assert(everyNthFrame >= 1, 'a gate that never fires is a black screen');

  final int everyNthFrame;

  int _count = 0;

  bool isDue() {
    final bool due = _count == 0;
    _count = (_count + 1) % everyNthFrame;
    return due;
  }
}
