import 'dart:async';

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/design_system_harness.dart';
import '../../../support/rebuild_counter.dart';

/// `EvaPullToRefresh`'s **behaviour** — one refresh per gesture, the child never
/// rebuilding, reduced motion, the announcement.
///
/// Its arithmetic lives next door in `eva_pull_to_refresh_test.dart`: the
/// transforms and the spring are asserted there without a pump, so a broken
/// spring does not read as a broken gesture and vice versa.
void main() {
  /// The page copy the widget is announced with. A literal here rather than an
  /// ARB lookup: this suite is about the *widget*, and `AppLocalizations` is the
  /// call sites' business.
  const String label = 'Refreshing the reading…';

  /// The scrollable under test. `AlwaysScrollableScrollPhysics` +
  /// `BouncingScrollPhysics` is the arrangement both real pages use — a list
  /// shorter than the viewport must still be draggable.
  Widget list() => ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    itemCount: 30,
    itemBuilder: (BuildContext context, int index) =>
        SizedBox(height: 40, child: Text('row $index')),
  );

  Future<void> pump(
    WidgetTester tester, {
    required Future<void> Function() onRefresh,
    Widget? child,
    bool enabled = true,
    bool disableAnimations = false,
  }) async {
    await pumpPrimitive(
      tester,
      EvaPullToRefresh(
        onRefresh: onRefresh,
        semanticsLabel: label,
        enabled: enabled,
        child: child ?? list(),
      ),
      disableAnimations: disableAnimations,
    );
    await tester.pump();
  }

  /// Drags the list down by [dy] in two moves, so the drag recogniser has an
  /// event to win the arena on and a second one to actually pull with.
  ///
  /// **Two moves rather than one `tester.drag`.** A single move both wins the
  /// arena and carries the distance, and `DragStartBehavior.start` then treats
  /// the winning event as the drag's origin — so the pull it produces is
  /// `dy - slop` at best and zero at worst, which would make every arithmetic
  /// assertion below depend on gesture-arena trivia instead of on the widget.
  Future<TestGesture> pull(WidgetTester tester, double dy) async {
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, kDragSlopDefault));
    await tester.pump();
    await gesture.moveBy(Offset(0, dy));
    await tester.pump();
    return gesture;
  }

  /// The indicator's opacity, read off the `Opacity` that wraps the star.
  ///
  /// The star is the only `FourPointedStar` in this tree, and `Opacity` is an
  /// exact-type finder, so the ancestor pair is unambiguous — asserted rather
  /// than assumed, because a second `Opacity` appearing between them would
  /// silently make this read the wrong one.
  double starOpacity(WidgetTester tester) {
    final Finder opacity = find.ancestor(
      of: find.byType(FourPointedStar),
      matching: find.byType(Opacity),
    );
    expect(opacity, findsOneWidget);
    return tester.widget<Opacity>(opacity).opacity;
  }

  /// Pump past the settle spring. The spring measures ~372ms; 600 is its budget
  /// with room to spare.
  ///
  /// **Two pumps, and the first one is not redundant.** `AnimationController`
  /// takes its origin from the first tick it receives, so a single
  /// `pump(600ms)` starts the spring and advances it by **zero** — the frame
  /// that follows is the one that actually moves it. The leading zero-duration
  /// pump also lets a completed `onRefresh` future's `finally` run before the
  /// frame under test.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  group('a drag past the threshold', () {
    testWidgets('refreshes exactly once', (WidgetTester tester) async {
      int refreshes = 0;
      await pump(tester, onRefresh: () async => refreshes++);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await tester.pump();

      expect(refreshes, 1);
      await settle(tester);
    });

    testWidgets('holds the indicator until the refresh completes', (
      WidgetTester tester,
    ) async {
      final Completer<void> done = Completer<void>();
      await pump(tester, onRefresh: () => done.future);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await tester.pump();

      // **Long enough that the scroll's own return spring has finished.** The
      // pull is also driven by `ScrollUpdateNotification`s, so a test that
      // completed the refresh while the list was still settling would pass even
      // if the widget never reset itself: the scroll would do it. Waiting here
      // makes the reset the only thing that can bring the star down.
      await tester.pump(const Duration(milliseconds: 800));

      expect(
        starOpacity(tester),
        1,
        reason: 'a refresh that has not finished must still say so',
      );

      done.complete();
      await settle(tester);

      expect(
        starOpacity(tester),
        0,
        reason: 'the star goes away when the work does',
      );
    });

    testWidgets('a second gesture while one is in flight does nothing', (
      WidgetTester tester,
    ) async {
      int refreshes = 0;
      final Completer<void> done = Completer<void>();
      await pump(
        tester,
        onRefresh: () {
          refreshes++;
          return done.future;
        },
      );

      final TestGesture first = await pull(tester, 200);
      await first.up();
      await tester.pump();

      final TestGesture second = await pull(tester, 200);
      await second.up();
      await tester.pump();

      expect(
        refreshes,
        1,
        reason:
            'two overlapping refreshes would stop the indicator on the first '
            'completion while the second is still running',
      );

      done.complete();
      await settle(tester);
    });
  });

  group('a drag below the threshold', () {
    testWidgets('does not refresh', (WidgetTester tester) async {
      int refreshes = 0;
      await pump(tester, onRefresh: () async => refreshes++);

      final TestGesture gesture = await pull(tester, 30);
      await gesture.up();
      await settle(tester);

      expect(refreshes, 0);
    });

    testWidgets('still shows the star while the finger is down', (
      WidgetTester tester,
    ) async {
      await pump(tester, onRefresh: () async {});

      final TestGesture gesture = await pull(tester, 8);

      expect(
        starOpacity(tester),
        greaterThan(0),
        reason: 'the gesture has to acknowledge the pull before it is armed',
      );
      expect(starOpacity(tester), lessThan(1));

      await gesture.up();
      await settle(tester);

      expect(
        starOpacity(tester),
        0,
        reason: 'an abandoned pull springs back rather than sticking',
      );
    });
  });

  group('an ordinary scroll', () {
    testWidgets('scrolling up never refreshes', (WidgetTester tester) async {
      int refreshes = 0;
      await pump(tester, onRefresh: () async => refreshes++);

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(ListView)),
      );
      await gesture.moveBy(const Offset(0, -kDragSlopDefault));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -300));
      await tester.pump();
      await gesture.up();
      await settle(tester);

      expect(refreshes, 0);
      expect(starOpacity(tester), 0);
    });

    testWidgets('a fling back to the top does not refresh', (
      WidgetTester tester,
    ) async {
      // The ballistic scroll emits `ScrollEndNotification` with no drag behind
      // it. A widget that refreshed on any scroll end would fire here, on a
      // scroll the reader never asked to be a refresh.
      int refreshes = 0;
      await pump(tester, onRefresh: () async => refreshes++);

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.fling(find.byType(ListView), const Offset(0, 400), 2000);
      await settle(tester);

      expect(refreshes, 0);
    });
  });

  group('the widget that owns the gesture', () {
    testWidgets('is not rebuilt by the pull; only the indicator is', (
      WidgetTester tester,
    ) async {
      await pump(tester, onRefresh: () async {});

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(ListView)),
      );
      await gesture.moveBy(const Offset(0, kDragSlopDefault));
      await tester.pump();

      // One frame of pull, measured at the element tree rather than guessed at.
      final RebuildCounter counter = await countRebuilds(tester, () async {
        await gesture.moveBy(const Offset(0, 60));
      });

      expect(
        counter.countOf(EvaPullToRefresh),
        0,
        reason:
            'a setState per scroll frame would rebuild the Stack, both '
            'listeners and the overlay positioning on every frame of the '
            'gesture. The pull is a ValueNotifier so that this stays zero.',
      );
      expect(
        counter.countOf(AnimatedBuilder),
        greaterThan(0),
        reason:
            'and the anti-vacuity half: a zero here as well would mean the star '
            'stopped moving, which is the other way this test could pass',
      );

      await gesture.up();
      await settle(tester);
    });
  });

  group('reduced motion', () {
    testWidgets('the gesture still works and the star still appears', (
      WidgetTester tester,
    ) async {
      int refreshes = 0;
      final Completer<void> done = Completer<void>();
      await pump(
        tester,
        disableAnimations: true,
        onRefresh: () {
          refreshes++;
          return done.future;
        },
      );

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await tester.pump();

      expect(refreshes, 1);
      expect(
        starOpacity(tester),
        1,
        reason:
            'a reader who asked for less motion still gets the state, just not '
            'the travelling',
      );

      done.complete();
      await settle(tester);
      expect(starOpacity(tester), 0);
    });

    testWidgets('nothing is scheduled while it waits', (
      WidgetTester tester,
    ) async {
      final Completer<void> done = Completer<void>();
      await pump(tester, disableAnimations: true, onRefresh: () => done.future);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await tester.pump();
      // Past the scroll's own return spring, so the only ticker that could be
      // left running is the indicator's.
      await tester.pump(const Duration(milliseconds: 900));

      expect(
        tester.binding.transientCallbackCount,
        0,
        reason:
            'reduced motion means no scheduled frames, so a repeating spin is '
            'exactly what this setting removes — and it is a ticker, so it '
            'costs the reader frames even when nothing on screen changes',
      );

      done.complete();
      await settle(tester);
    });
  });

  group('enabled: false', () {
    testWidgets('the gesture is inert', (WidgetTester tester) async {
      int refreshes = 0;
      await pump(tester, enabled: false, onRefresh: () async => refreshes++);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await settle(tester);

      expect(refreshes, 0);
      expect(
        starOpacity(tester),
        0,
        reason: 'a gesture that cannot act must not pretend it did',
      );
    });
  });

  group('the announcement', () {
    testWidgets('exists only while a refresh is in flight', (
      WidgetTester tester,
    ) async {
      final Completer<void> done = Completer<void>();
      await pump(tester, onRefresh: () => done.future);

      bool announced() =>
          semanticsTree(tester)
              .any((SemanticsData data) => data.label == label);

      expect(announced(), isFalse, reason: 'nothing is happening yet');

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await tester.pump();

      expect(announced(), isTrue);

      done.complete();
      await settle(tester);

      expect(
        announced(),
        isFalse,
        reason: 'a live region left behind is read on the next screen',
      );
    });
  });
}
