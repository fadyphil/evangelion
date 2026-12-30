import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class EvaMotion {
  static const Duration fast = Duration(milliseconds: 150);

  static const Duration base = Duration(milliseconds: 200);

  static const Duration screen = Duration(milliseconds: 250);

  static const Duration fleck = Duration(seconds: 2);

  static const Duration skeletonShimmer = Duration(milliseconds: 1600);

  static const Duration dockBeam = Duration(milliseconds: 450);

  static const Duration dockFade = Duration(milliseconds: 300);

  static const Duration dockInk = Duration(milliseconds: 250);

  static const Duration dockRipple = Duration(milliseconds: 2600);

  static const Curve fastCurve = Curves.easeOut;

  static const Curve baseCurve = Curves.easeOut;

  static const Curve screenCurve = Curves.easeOutCubic;

  static const Curve fleckCurve = Curves.easeOut;

  static const Curve dockRippleCurve = Cubic(0, 0, 0.2, 1);

  static const Curve interactiveCurve = Curves.easeOutExpo;

  static final SpringDescription achievementSpring =
      SpringDescription.withDurationAndBounce(
        duration: achievementDuration,
        bounce: achievementBounce,
      );

  static const Curve achievementCurve = Curves.easeOutBack;

  static const double achievementBounce = 0.38;

  static const Duration achievementDuration = Duration(milliseconds: 180);

  static const Duration achievementSettle = Duration(milliseconds: 344);

  static const Duration achievementExit = Duration(milliseconds: 220);

  static double get achievementDampingRatio =>
      achievementSpring.damping /
      (2 * math.sqrt(achievementSpring.mass * achievementSpring.stiffness));

  static bool get achievementOvershoots => achievementDampingRatio < 1.0;

  // ---------------------------------------------------------------------------
  // The pull-to-refresh release.
  //
  // **A spring, not a curve**, for the reason `achievementSpring` is: a finger
  // lets go at an arbitrary velocity and the indicator has to land from wherever
  // it was. A `Duration` + `Curve` pair can only start at a tween's begin and end
  // at its end, which is why `RefreshIndicator` jumps when it takes over from the
  // gesture — the stock widget cannot represent "carry on from here".
  //
  // `bounce: 0.30` measures a damping ratio of 0.70, a peak of ~4.6% past the
  // target and a settle at ~372ms, so the release overshoots enough to read as a
  // spring and not enough to read as a bounce. All three properties are asserted
  // by driving a real `SpringSimulation` in `eva_pull_to_refresh_test.dart`, not
  // by reading these tokens back — the nominal 180ms is **not** the settle time,
  // which is why the budget is asserted against the driven spring.
  // ---------------------------------------------------------------------------

  static const Duration pullSettleDuration = Duration(milliseconds: 180);

  static const double pullBounce = 0.30;

  static final SpringDescription pullSpring =
      SpringDescription.withDurationAndBounce(
        duration: pullSettleDuration,
        bounce: pullBounce,
      );

  static double get pullDampingRatio =>
      pullSpring.damping /
      (2 * math.sqrt(pullSpring.mass * pullSpring.stiffness));

  static bool get pullOvershoots => pullDampingRatio < 1.0;

  static const double screenSlidePixels = 8;

  static Offset screenSlideBeginFor(double height) =>
      Offset(0, height > 0 ? screenSlidePixels / height : 0);

  static Widget fadeSlide(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final Animation<double> progress = MediaQuery.disableAnimationsOf(context)
        ? kAlwaysCompleteAnimation
        : animation;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return FadeTransition(
          opacity: progress.drive(CurveTween(curve: screenCurve)),
          child: SlideTransition(
            position: progress.drive(
              Tween<Offset>(
                begin: screenSlideBeginFor(constraints.maxHeight),
                end: Offset.zero,
              ).chain(CurveTween(curve: screenCurve)),
            ),
            child: child,
          ),
        );
      },
    );
  }

  static const Duration routeTransition = Duration(milliseconds: 400);

  static const double goneRightFraction = 0.38;

  static const double goneLeftFraction = -0.28;

  static const double goneRightScale = 0.98;

  static const double goneLeftScale = 0.96;

  static const double tabPreOffset = 10;

  static const double tabPreScale = 0.985;

  static Widget goneSlide(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);

    final Animation<double> enter = reduced
        ? kAlwaysCompleteAnimation
        : animation;
    final Animation<double> covered = reduced
        ? kAlwaysDismissedAnimation
        : secondaryAnimation;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[enter, covered]),
          child: child,
          builder: (BuildContext context, Widget? page) {
            final double enterT = interactiveCurve.transform(enter.value);
            final double coveredT = interactiveCurve.transform(covered.value);
            final double dx =
                constraints.maxWidth *
                (goneRightFraction * (1 - enterT) +
                    goneLeftFraction * coveredT);
            final double scale =
                _lerp(goneRightScale, 1, enterT) *
                _lerp(1, goneLeftScale, coveredT);
            final double opacity = math.min(enterT, 1 - coveredT);
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(dx, 0),
                child: Transform.scale(scale: scale, child: page),
              ),
            );
          },
        );
      },
    );
  }

  static const double tabOutOffset = 6;

  static const double tabOutScale = 0.99;

  static const Duration tabTransition = Duration(milliseconds: 400);

  static Widget tabSwap(
    BuildContext context,
    Widget child,
    Animation<double> animation,
  ) {
    final Animation<double> progress = MediaQuery.disableAnimationsOf(context)
        ? kAlwaysCompleteAnimation
        : animation;

    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (BuildContext context, Widget? page) {
        final double t = interactiveCurve.transform(progress.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, tabPreOffset * (1 - t)),
            child: Transform.scale(
              scale: _lerp(tabPreScale, 1, t),
              child: page,
            ),
          ),
        );
      },
    );
  }

  static double _lerp(double a, double b, double t) => a * (1 - t) + b * t;
}

final class EvaShake extends Curve {
  const EvaShake();
  static const Duration duration = Duration(milliseconds: 450);

  @override
  double transform(double t) {
    const List<(double, double)> keys = <(double, double)>[
      (0.0, 0),
      (0.2, -8),
      (0.4, 8),
      (0.6, -5),
      (0.8, 5),
      (1.0, 0),
    ];
    for (int i = 0; i < keys.length - 1; i++) {
      final (double t0, double x0) = keys[i];
      final (double t1, double x1) = keys[i + 1];
      if (t <= t1) {
        final double f = (t - t0) / (t1 - t0);
        return x0 + (x1 - x0) * f;
      }
    }
    return 0;
  }
}
