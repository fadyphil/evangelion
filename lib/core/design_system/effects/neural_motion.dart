import 'package:evangelion/core/design_system/effects/ambient_tick_budget.dart';
import 'package:evangelion/core/design_system/effects/lumen_clock.dart';
import 'package:evangelion/core/design_system/effects/lumen_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;

class EvaNeuralMotion extends ChangeNotifier {
  EvaNeuralMotion({
    required this.float,
    required this.lumen,
    DateTime Function()? now,
    this.budget = const AmbientTickBudget(
      paintEveryNTick: 1,
      notifyEveryNTick: 1,
    ),
  }) : lumenScene = LumenScene(clock: lumen, now: now, budget: budget) {
    _sources = Listenable.merge(<Listenable>[float, lumen]);
    _sources.addListener(_onSourceChanged);
  }

  late final Listenable _sources;

  final AmbientTickBudget budget;

  bool _notifiedThisFrame = false;
  bool _disposed = false;

  void _onSourceChanged() {
    if (_disposed || _notifiedThisFrame) return;
    _notifiedThisFrame = true;

    if (_notifyGate.isDue()) {
      notifyListeners();
    }
    SchedulerBinding.instance.addPostFrameCallback((Duration _) {
      _notifiedThisFrame = false;
    });
  }

  late final AmbientTickGate _notifyGate = budget.notifyGate;

  final AnimationController float;

  final TickedLumenClock lumen;

  final LumenScene lumenScene;

  Listenable get repaint => this;

  double get floatValue => float.value;

  void setAnimationsEnabled({required bool enabled}) {
    if (enabled) {
      float.repeat();

      lumen.setReducedMotion(reducedMotion: false);
      lumen.ticker.repeat();
    } else {
      float.stop(canceled: false);

      lumen.ticker.stop(canceled: false);
      lumen.setReducedMotion(reducedMotion: true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sources.removeListener(_onSourceChanged);

    lumenScene.dispose();

    lumen.dispose();
    float.dispose();
    lumen.ticker.dispose();
    super.dispose();
  }
}

class NeuralMotionScope extends StatefulWidget {
  const NeuralMotionScope({
    required this.child,
    this.animationsEnabled,
    this.now,
    this.budget,
    super.key,
  });

  final Widget child;

  final bool? animationsEnabled;

  final DateTime Function()? now;

  final AmbientTickBudget? budget;

  static EvaNeuralMotion of(BuildContext context) {
    final _NeuralMotionScopeInherited? scope = context
        .dependOnInheritedWidgetOfExactType<_NeuralMotionScopeInherited>();
    assert(
      scope != null,
      'NeuralMotionScope is missing above this widget. It is mounted once, '
      'above MaterialApp — see lib/app/app.dart.',
    );
    return scope!.motion;
  }

  @override
  State<NeuralMotionScope> createState() => _NeuralMotionScopeState();
}

class _NeuralMotionScopeState extends State<NeuralMotionScope>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final EvaNeuralMotion _motion = _buildMotion();

  bool get _enabled =>
      widget.animationsEnabled ??
      WidgetsBinding
              .instance
              .platformDispatcher
              .accessibilityFeatures
              .disableAnimations ==
          false;

  EvaNeuralMotion _buildMotion() {
    final AnimationController float = AnimationController(
      vsync: this,
      duration: kFloatPeriod,

      animationBehavior: AnimationBehavior.preserve,
    );
    final AnimationController lumenTicker = AnimationController(
      vsync: this,
      duration: kLumenClockPeriod,

      animationBehavior: AnimationBehavior.preserve,
    );
    final EvaNeuralMotion motion = EvaNeuralMotion(
      float: float,
      lumen: TickedLumenClock(ticker: lumenTicker),
      now: widget.now,

      budget: widget.budget ?? AmbientTickBudget.resolveForPlatform(),
    );

    motion.setAnimationsEnabled(enabled: _enabled);
    return motion;
  }

  @override
  void initState() {
    super.initState();

    if (widget.animationsEnabled == null) {
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void didUpdateWidget(NeuralMotionScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationsEnabled != widget.animationsEnabled) {
      _motion.setAnimationsEnabled(enabled: _enabled);
    }
  }

  @override
  void didChangeAccessibilityFeatures() {
    super.didChangeAccessibilityFeatures();

    if (widget.animationsEnabled == null) {
      _motion.setAnimationsEnabled(enabled: _enabled);
    }
  }

  @override
  void dispose() {
    if (widget.animationsEnabled == null) {
      WidgetsBinding.instance.removeObserver(this);
    }

    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _NeuralMotionScopeInherited(motion: _motion, child: widget.child);
}

class _NeuralMotionScopeInherited extends InheritedWidget {
  const _NeuralMotionScopeInherited({
    required this.motion,
    required super.child,
  });

  final EvaNeuralMotion motion;

  @override
  bool updateShouldNotify(_NeuralMotionScopeInherited oldWidget) =>
      !identical(motion, oldWidget.motion);
}

const Duration kFloatPeriod = Duration(seconds: 20);

const Duration kLumenClockPeriod = Duration(hours: 1);
