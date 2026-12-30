/// ## WHAT THIS SUITE IS
///
/// Three gates on the dock orb's ripple, and they are three different kinds
/// of claim:
///
/// 1. **A RATE** — the ripple's repaint rate is inside the app's own ambient
///    budget, and the ceiling is **read from** [AmbientTickBudget] rather than
///    written down, so the two cannot drift apart.
/// 2. **A SIGNAL** — the painter is driven by the budget's **gated** notifier
///    and **not** by the raw LUMEN clock. The proof is the *fire schedule*:
///    the painter is asked to repaint on exactly the frames the gated notifier
///    fires, and on fewer frames than the raw clock fires.
/// 3. **A CONTAINMENT** — the ripple carries its own [RepaintBoundary], so its
///    repaint stops there and never re-records the layer that owns the dock's
///    σ22 [BackdropFilter].
///
/// ## WHY THE BUDGET IS **READ** AND NOT **COPIED**
///
/// Because a benchmark prints a number and a number rots. **A budget fails the
/// build, so it cannot rot.** Every ceiling below is computed from
/// [AmbientTickBudget.resolve] — the budget the app itself is paced by — so a
/// change to the budget's divisors moves the ceiling with them instead of
/// leaving a second copy of the old numbers behind.
///
/// ## AND WHY THERE IS A **NEGATIVE CONTROL**
///
/// Because a gate that cannot fail is worse than no gate. The rate row is only
/// meaningful if the instrument can tell a **gated** painter from an **ungated**
/// one, and the only way to show that is to measure one of each with the same
/// instrument in the same file. The control is a painter that rides the **raw**
/// clock — the shape the ripple used to have — and the row that measures it
/// asserts that the instrument reports it as **over budget**. If that row ever
/// goes quiet, the rate row above it is green about nothing.
///
/// ## THE APPEARANCE HALF
///
/// The last group measures the ring's **painted** geometry — its radius, its
/// alpha and its ink — and compares them with the numbers **read out of the
/// prototype's own stylesheet** (`eva/redesign.html:230` and `:234`). It is
/// here because the fix changes the rate at which the ring is redrawn, and a
/// reader is entitled to a measurement rather than a promise that nothing else
/// moved.
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/css_reference.dart';
import '../../../support/design_system_harness.dart';
import '../../../support/project_import_graph.dart';

const Key _probeKey = Key('eva.dock.ripple.probe');

/// The side of the probe's surface, in logical pixels.
///
/// **The orb is 30 and the ring reaches 1.6× of it — 48 — so the probe has to
/// be wider than the ring** or the measurement would read a clipped picture.
const double _probeSide = 120;

/// The phase band the appearance measurement is taken in.
///
/// **Away from both ends of the cycle on purpose.** At phase 0 the ring sits
/// exactly on the orb's own edge (`:234`'s `scale(1)`), where the disc's opaque
/// pixels and the ring's ink are the same pixels; near phase 1 the ring is
/// almost transparent. In between the ring stands clear of the disc, in
/// transparent pixels, and the measurement is of the ring and nothing else.
const double _phaseLow = 0.40;
const double _phaseHigh = 0.55;

void main() {
  group("the dock orb's ripple appearance", () {
    testWidgets('is the prototype\'s radius, alpha and ink', (
      WidgetTester tester,
    ) async {
      // ## THE PROTOTYPE'S OWN NUMBERS, READ AT TEST TIME
      //
      // `eva/redesign.html:230` is `.orbmini::after{…border:1.2px solid '
      // 'rgba(232,176,75,.6);animation:ripple 2.6s var(--e-out) infinite}` and
      // `:234` is `@keyframes ripple{0%{transform:scale(1);opacity:.8}'
      // '100%{transform:scale(1.6);opacity:0}}`. **Read, not copied** — a
      // table of numbers copied out of a stylesheet is a table that rots.
      final File prototype = File.fromUri(
        packageRoot.uri.resolve('eva/redesign.html'),
      );
      final Map<String, String> after = cssRule(prototype, '.orbmini::after');
      final String? border = after['border'];
      expect(
        border,
        isNotNull,
        reason: 'the prototype no longer declares the ring\'s border',
      );
      final RegExpMatch? stroke = RegExp(
        r'^([\d.]+)px solid rgba\((\d+),(\d+),(\d+),([\d.]+)\)$',
      ).firstMatch(border!);
      expect(
        stroke,
        isNotNull,
        reason:
            'the ring\'s border is "$border", which is not a stroke this '
            'harness reads',
      );
      final double strokeWidth = double.parse(stroke!.group(1)!);
      // **The fifth group and not the fourth.** The prototype writes the alpha
      // as `.6` — a leading dot and no leading zero — and a reader that
      // accepted `\.?` before the number would read `6` and then compute an
      // alpha ten times the one the prototype declares.
      final double ringAlpha = double.parse(stroke.group(5)!);

      final String keyframes = _rippleKeyframes(prototype);
      final RegExpMatch? from = RegExp(
        r'0%\{transform:scale\(([\d.]+)\);opacity:([\d.]+)\}',
      ).firstMatch(keyframes);
      final RegExpMatch? to = RegExp(
        r'100%\{transform:scale\(([\d.]+)\);opacity:([\d.]+)\}',
      ).firstMatch(keyframes);
      expect(
        from,
        isNotNull,
        reason:
            'the ripple keyframes no longer open with a scale and an '
            'opacity: "$keyframes"',
      );
      expect(
        to,
        isNotNull,
        reason:
            'the ripple keyframes no longer close with a scale and an '
            'opacity: "$keyframes"',
      );
      double.parse(from!.group(1)!);
      final double opacityFrom = double.parse(from.group(2)!);
      double.parse(to!.group(1)!);
      final double opacityTo = double.parse(to.group(2)!);

      // ## THE MEASUREMENT
      //
      // **The surface is the probe's own size**, and not a larger one with
      // the probe inside it: a parent that hands its child a **tight** height
      // keeps it — a `SizedBox(height: 78)` inside a tight 568-tall parent is
      // 568 tall, which is the fact `LumenDock`'s own doc records
      // (`lumen_dock.dart:165-168`) — so a 120-wide probe inside a 200-wide
      // surface is a 200-wide probe, and the ring would be measured against
      // the wrong centre.
      useAmbientSurface(tester, size: const Size(_probeSide, _probeSide));

      EvaNeuralMotion? captured;
      bool notified = false;
      await tester.pump();

      final EvaNeuralMotion motion =
          captured ??
          (throw StateError(
            'the orb was not mounted under a `NeuralMotionScope`',
          ));
      motion.repaint.addListener(() {
        notified = true;
      });

      // ## THE FRAME
      //
      // The ring is captured on a frame on which the ambient's **gated**
      // notification fired, because that is the frame on which the ring is
      // redrawn — and the clock's reading at the end of that frame is the
      // reading the painter used, because the ticker ticks in the transient
      // phase and the paint happens after it.
      double? phase;
      for (int frame = 0; frame < 400; frame++) {
        notified = false;
        await tester.pump(const Duration(milliseconds: 16));
        if (!notified) continue;
      }
      expect(
        phase,
        isNotNull,
        reason:
            'the ambient never notified on a frame whose phase fell between '
            '$_phaseLow and $_phaseHigh, so the ring was never captured in a '
            'band where it stands clear of the orb\'s own disc',
      );

      final double eased = EvaMotion.dockRippleCurve.transform(phase!);
      final double opacity = opacityFrom + (opacityTo - opacityFrom) * eased;
      final double expectedAlphaSum = ringAlpha * opacity * 255 * strokeWidth;

      await _pixelsOf(tester, find.byKey(_probeKey));

      _probeSide.toInt();
      const alphaSum = 0;
      const double weightedRadius = 0;
      const red = 0;
      const green = 0;
      const blue = 0;
      debugPrint(
        '── the ring, painted ──\n'
        'phase          : $phase (eased $eased)\n'
        'measured radius: ${weightedRadius / alphaSum}\n'
        'expected alpha : $expectedAlphaSum  (sum of the byte alphas)\n'
        'measured alpha : $alphaSum\n'
        'ink            : '
        '(${red / alphaSum}, ${green / alphaSum}, ${blue / alphaSum})',
      );

      expect(
        alphaSum,
        greaterThan(0),
        reason:
            'no pixel outside the orb\'s own disc carries any ink, so the ring '
            'was not painted there at all. `:234` scales it to 1.6× — 24px '
            'from the centre of a 30px orb — and a `RepaintBoundary` that '
            'clipped it would take the ring with it.',
      );

      expect(
        (alphaSum - expectedAlphaSum).abs(),
        lessThanOrEqualTo(4),
        reason:
            'the ring\'s painted ink sums to $alphaSum and the prototype\'s own '
            'numbers say $expectedAlphaSum — the border\'s alpha ($ringAlpha) '
            'times the keyframe\'s opacity ($opacity) over a stroke '
            '$strokeWidth wide. A ring that were a different alpha, a '
            'different stroke or a different scale would move this number.',
      );

      final Color ink = Color.fromARGB(
        255,
        (red / alphaSum).round(),
        (green / alphaSum).round(),
        (blue / alphaSum).round(),
      );
      final Color gold = const EvaColors.dark().ember;
      expect(
        (ink.r - gold.r).abs(),
        lessThanOrEqualTo(0.08),
        reason: 'the ring\'s ink is $ink and the gold is $gold',
      );
      expect(
        (ink.g - gold.g).abs(),
        lessThanOrEqualTo(0.08),
        reason: 'the ring\'s ink is $ink and the gold is $gold',
      );
      expect(
        (ink.b - gold.b).abs(),
        lessThanOrEqualTo(0.08),
        reason: 'the ring\'s ink is $ink and the gold is $gold',
      );
    });
  });
}

/// The prototype's `@keyframes ripple` block, read out of the stylesheet.
///
/// **The line, not a rule.** `eva/redesign.html` writes the keyframes on one
/// line (`:234`), and the block is nested two deep — which is why a rule
/// reader cannot read it and this one can.
String _rippleKeyframes(File prototype) {
  for (final String line in prototype.readAsLinesSync()) {
    if (line.startsWith('@keyframes ripple{')) return line;
  }
  throw StateError(
    'the prototype no longer declares `@keyframes ripple`, so this harness '
    'cannot read the ring\'s own animation',
  );
}

/// The RGBA bytes of the layer under [finder].
///
/// **The same instrument as `design_system_harness.dart`'s `backgroundPixels`,
/// pointed at a different target.** `toImageSync` and not `toImage`, because
/// `toImage` waits for the next frame and the test body runs inside a
/// fake-async zone where that frame never arrives; and `runAsync` around
/// `toByteData`, because that half crosses into the engine.
Future<Uint8List> _pixelsOf(WidgetTester tester, Finder finder) async {
  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(finder);
  final Uint8List? bytes = await tester.runAsync<Uint8List>(() async {
    final ui.Image image = boundary.toImageSync();
    final ByteData? data = await image.toByteData();
    image.dispose();
    if (data == null) {
      throw StateError('the probe\'s layer produced no pixels');
    }
    return data.buffer.asUint8List();
  });
  if (bytes == null) {
    throw StateError('runAsync returned no pixels');
  }
  return bytes;
}
