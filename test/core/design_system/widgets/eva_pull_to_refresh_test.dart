import 'dart:math' as math;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pull-to-refresh gesture's **pure** half — the transforms and the spring,
/// with no widget and no pump.
///
/// ## WHY THE TRANSFORMS ARE FUNCTIONS AND NOT `setState` ARITHMETIC
///
/// Everything the indicator draws is a function of one number: *how far the
/// reader has pulled*. Writing those as top-level functions means each one can
/// be asserted at its endpoints and at its saturation without a `WidgetTester`,
/// which is both the cheapest kind of test in this repository and the only kind
/// that can state *"a drag twice the threshold is still one threshold of
/// progress"* without measuring a pixel.
///
/// The widget tests next door are about **behaviour** — one refresh per gesture,
/// the child never rebuilding, reduced motion. These are about arithmetic, and
/// keeping them apart means a broken spring does not read as a broken gesture.
void main() {
  group('evaPullResistance', () {
    test('nothing pulled is nothing resisted', () {
      expect(evaPullResistance(0), 0);
    });

    test('it damps: the star always moves less than the finger', () {
      for (final double raw in <double>[1, 10, 50, 94.7, 200, 1000]) {
        expect(
          evaPullResistance(raw),
          lessThan(raw),
          reason: 'a 1:1 drag is not a pull, it is a scroll',
        );
      }
    });

    test(
      'it is monotonic, so pulling further never moves the star back up',
      () {
        double previous = -1;
        for (double raw = 0; raw <= 600; raw += 5) {
          final double resisted = evaPullResistance(raw);
          expect(resisted, greaterThanOrEqualTo(previous));
          previous = resisted;
        }
      },
    );

    test('it saturates, so a very long drag cannot send the star off-screen', () {
      // The asymptote is `kEvaPullResistanceScale`; a 10 000px drag — which a
      // fling on a large screen can produce — must still be bounded by it. The
      // bound is approached rather than reached, so the second assertion is a
      // ratio and not an equality: 97% at 10 000px, and 99.7% at 100 000.
      expect(
        evaPullResistance(10000),
        lessThanOrEqualTo(kEvaPullResistanceScale),
      );
      expect(
        evaPullResistance(10000) / kEvaPullResistanceScale,
        greaterThan(0.9),
        reason: 'saturating too early would make a long drag feel dead',
      );
      expect(
        evaPullResistance(100000) / kEvaPullResistanceScale,
        greaterThan(0.99),
      );
    });

    test('the threshold is reachable by an ordinary drag', () {
      // The contract a reader feels: dragging ~200px down must arm the gesture,
      // and dragging ~40px must not. If the resistance curve ever changes so
      // that one of these flips, this is the row that says so.
      expect(evaPullResistance(200), greaterThan(kEvaPullThreshold));
      expect(evaPullResistance(40), lessThan(kEvaPullThreshold));
    });
  });

  group('evaPullProgress', () {
    test('it runs from 0 at rest to exactly 1 at the threshold', () {
      expect(evaPullProgress(0), 0);
      expect(evaPullProgress(kEvaPullThreshold), 1);
      expect(evaPullProgress(kEvaPullThreshold / 2), closeTo(0.5, 0.0001));
    });

    test('it is clamped, so a long pull cannot ask for 250% of anything', () {
      expect(evaPullProgress(kEvaPullThreshold * 2.5), 1);
      expect(evaPullProgress(-20), 0);
    });
  });

  group('evaPullArmed', () {
    test('the threshold is the boundary, and it is inclusive', () {
      expect(evaPullArmed(kEvaPullThreshold - 0.1), isFalse);
      expect(evaPullArmed(kEvaPullThreshold), isTrue);
    });
  });

  group('the star', () {
    test(
      'it starts small and reaches its full size exactly at the threshold',
      () {
        expect(evaStarScaleFor(0), kEvaPullStarMinScale);
        expect(evaStarScaleFor(1), 1.0);
      },
    );

    test(
      'it grows monotonically, and the ease means it grows fastest early',
      () {
        double previous = -1;
        for (double t = 0; t <= 1; t += 0.02) {
          final double scale = evaStarScaleFor(t);
          expect(scale, greaterThanOrEqualTo(previous));
          previous = scale;
        }
        expect(
          evaStarScaleFor(0.25) - evaStarScaleFor(0),
          greaterThan(evaStarScaleFor(1) - evaStarScaleFor(0.75)),
          reason: 'an ease-out answers the first millimetre of drag',
        );
      },
    );

    test('it fades in over the first third and is solid for the rest', () {
      expect(evaStarOpacityFor(0), 0);
      expect(evaStarOpacityFor(kEvaPullFadeIn), 1);
      expect(evaStarOpacityFor(1), 1);
      expect(evaStarOpacityFor(0.5), 1);
      expect(evaStarOpacityFor(kEvaPullFadeIn / 2), closeTo(0.5, 0.0001));
    });

    test('it turns half a revolution across the pull', () {
      expect(evaStarTurnFor(0), 0);
      expect(evaStarTurnFor(1), closeTo(math.pi, 1e-9));
      expect(evaStarTurnFor(0.5), closeTo(math.pi / 2, 1e-9));
    });

    test('the turn both ends somewhere a four-pointed star looks at rest', () {
      //   A four-pointed star is symmetric under π/2, so a **π** turn ends on the
      //   same silhouette it started on while the halfway point is the 45° pose
      //   the eye actually notices. Turning 45° in total would have made the
      //   whole gesture invisible.
      expect(evaStarTurnFor(1) / (math.pi / 2), closeTo(2, 1e-9));
    });

    test('every transform survives a progress outside the unit interval', () {
      // `evaPullProgress` clamps, so this is belt and braces — but a caller
      // passing `pull / threshold` by hand must not produce a negative scale or
      // a NaN, which is a blank star rather than a failure.
      for (final double t in <double>[-1, -0.5, 1.5, 4]) {
        expect(evaStarScaleFor(t), inInclusiveRange(0, 1));
        expect(evaStarOpacityFor(t), inInclusiveRange(0, 1));
        expect(evaStarTurnFor(t), inInclusiveRange(0, math.pi));
        expect(evaStarTurnFor(t).isFinite, isTrue);
      }
    });
  });

  group('the pull spring', () {
    // ## MEASURED, NOT READ OFF THE TOKEN
    //
    // `SpringDescription.withDurationAndBounce` derives stiffness from a
    // **nominal** duration that is not the settle time, so
    // `expect(EvaMotion.pullSettleDuration, …)` would be a wrong number asked to
    // confirm itself. `eva_motion_test.dart`'s achievement group records the same
    // lesson; this drives a real `SpringSimulation` for the same reason.

    /// Drives the token's spring from 0 to 1 and reports what it actually did.
    ({double peak, double settledAt}) drive() {
      final SpringSimulation sim = SpringSimulation(
        EvaMotion.pullSpring,
        0,
        1,
        0,
      );
      double peak = 0.0;
      double settledAt = 0.0;
      for (double t = 0.0; t <= 2.0; t += 0.002) {
        final double x = sim.x(t);
        if (x > peak) peak = x;
        if (sim.isDone(t)) {
          settledAt = t;
          break;
        }
      }
      return (peak: peak, settledAt: settledAt);
    }

    test('overshoots, which is the whole reason it is a spring', () {
      expect(EvaMotion.pullOvershoots, isTrue);
      expect(EvaMotion.pullDampingRatio, closeTo(0.70, 0.005));

      final double peak = drive().peak;
      expect(
        peak,
        greaterThan(1.0),
        reason: 'a peak at or below 1.0 is a curve wearing a spring\'s name',
      );
      expect(
        peak,
        lessThan(1.12),
        reason: 'a settle is a release, not a bounce back into the reader',
      );
    });

    test('settles inside a gesture\'s budget', () {
      final double settledAt = drive().settledAt * 1000;
      expect(settledAt, lessThan(400));
      expect(
        settledAt,
        greaterThan(120),
        reason: 'a spring that snaps reads as a step cut, not a release',
      );
    });
  });
}
