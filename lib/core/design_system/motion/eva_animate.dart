import 'package:evangelion/core/design_system/tokens/eva_motion.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EvaAnimate extends StatefulWidget {
  const EvaAnimate({
    required this.effects,
    required this.child,
    this.trigger,
    super.key,
  });

  final List<Effect<dynamic>> effects;

  final Widget child;

  final Object? trigger;

  @override
  State<EvaAnimate> createState() => _EvaAnimateState();
}

class _EvaAnimateState extends State<EvaAnimate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Duration? get _longest {
    Duration? longest;
    for (final Effect<dynamic> effect in widget.effects) {
      final Duration duration = effect.duration ?? EvaMotion.base;
      if (longest == null || duration > longest) longest = duration;
    }
    return longest;
  }

  bool get _enabled => !MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _longest ?? EvaMotion.base,
    );

    _controller.value = 0.0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void didUpdateWidget(EvaAnimate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      _play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play() {
    if (!mounted) return;
    if (!_enabled) {
      _controller.value = 1.0;
      return;
    }

    _controller.value = 0.0;
    final Duration? longest = _longest;
    if (longest != null) _controller.duration = longest;

    _controller.animateTo(1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Animate(
      controller: _controller,

      autoPlay: false,
      effects: widget.effects,
      child: widget.child,
    );
  }
}

enum MotionMoment {
  routine(EvaMotion.base, EvaMotion.interactiveCurve),

  screen(EvaMotion.screen, EvaMotion.interactiveCurve),

  achievement(EvaMotion.achievementSettle, EvaMotion.achievementCurve),

  achievementExit(EvaMotion.achievementExit, EvaMotion.achievementCurve);

  const MotionMoment(this.duration, this.curve);

  final Duration duration;

  final Curve curve;

  FadeEffect fadeIn({double begin = 0.0}) =>
      FadeEffect(duration: duration, curve: curve, begin: begin, end: 1.0);

  FadeEffect fadeOut({double end = 0.0}) =>
      FadeEffect(duration: duration, curve: curve, begin: 1.0, end: end);

  SlideEffect slide(Offset begin, {Offset? end}) => SlideEffect(
    duration: duration,
    curve: curve,
    begin: begin,
    end: end ?? Offset.zero,
  );

  MoveEffect move(Offset begin, {Offset? end}) => MoveEffect(
    duration: duration,
    curve: curve,
    begin: begin,
    end: end ?? Offset.zero,
  );

  List<Effect<dynamic>> entrance(Offset enter) => <Effect<dynamic>>[
    move(enter),
    fadeIn(),
  ];

  ScaleEffect scaleFrom(double from, {Alignment? alignment}) => ScaleEffect(
    duration: duration,
    curve: curve,
    begin: Offset(from, from),
    end: const Offset(1.0, 1.0),
    alignment: alignment,
  );

  ShakeEffect shake({
    double hz = ShakeEffect.defaultHz,
    Offset offset = Offset.zero,
    double rotation = 0.0,
  }) => ShakeEffect(
    duration: duration,
    curve: curve,
    hz: hz,
    offset: offset,
    rotation: rotation,
  );

  SaturateEffect saturate({double end = 1.0, double? begin}) =>
      SaturateEffect(duration: duration, curve: curve, begin: begin, end: end);

  static const double desaturated = 0.25;
}

bool momentOvershoots(MotionMoment moment) {
  double peak = 0.0;
  for (double t = 0.0; t <= 1.0; t += 0.01) {
    final double y = moment.curve.transform(t);
    if (y > peak) peak = y;
  }

  return peak > 1.0 + 1e-6;
}

void installPackageDefaults() {
  Animate.defaultDuration = EvaMotion.base;
  Animate.defaultCurve = EvaMotion.interactiveCurve;
}
