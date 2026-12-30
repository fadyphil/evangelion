import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/presentation/bloc/reading_cubit.dart';
import 'package:evangelion/features/reading/presentation/pages/reading_page.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_pill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/reading_harness.dart';

/// `/reading`'s pull-to-refresh **wiring** — the gesture, the cubit and the
/// cache-bypassing port call it makes.
///
/// `EvaPullToRefresh`'s own behaviour is pinned in
/// `eva_pull_to_refresh_gesture_test.dart` and `ReadingCubit.refresh`'s state
/// contract in `reading_cubit_test.dart`. What neither can see is the sentence
/// in between: that a drag on *this* list calls `refresh` with *this* arm.
/// A page that wired `passage.language` instead of the dial's arm would pass
/// both suites and refresh the arm the reader already left.
void main() {
  /// Two moves rather than one `tester.drag`, for the gesture test's reason:
  /// a single move both wins the arena and carries the distance, and
  /// `DragStartBehavior.start` then treats the winning event as the origin.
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

  /// Lets the refresh round trip and the indicator's settle land.
  ///
  /// Also pumps **past focus mode's idle timer**: a pull is pointer activity,
  /// and a timer left pending at the end of a test is a failure that says
  /// nothing about the test.
  Future<void> letRefreshLand(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(focusIdleDelay + const Duration(milliseconds: 100));
  }

  group('a pull past the threshold', () {
    testWidgets('re-asks the port with the cache bypassed, once', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);
      final int callsBefore = h.readings.calls;

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await letRefreshLand(tester);

      expect(h.readings.forced, <ReadingLanguage>[ReadingLanguage.english]);
      expect(h.readings.calls, callsBefore + 1);
    });

    testWidgets('keeps the passage on screen throughout', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);
      final String? readingBefore = h.cubit.state.scripture?.readingId;

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await letRefreshLand(tester);

      expect(h.cubit.state.status, ReadingStatus.ready);
      expect(h.cubit.state.scripture?.readingId, readingBefore);
      expect(
        h.cubit.state.isRefreshing,
        isFalse,
        reason: 'the flag is cleared when the round trip ends, not before',
      );
    });
  });

  group('the arm the dial is on', () {
    // Armed through the dial rather than an `ar` locale pump: the dial is the
    // path a reader takes, and it is the only writer of `_arm` besides the
    // locale. (An `ar` pump would also trip the tree's known `material_ui`
    // delegate warning, which is not this feature's to fix.)
    testWidgets('after switching to Arabic, a pull refreshes Arabic', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness(
        scriptureByLanguage: <ReadingLanguage, Result<ScriptureText>>{
          ReadingLanguage.arabic: const Right<Failure, ScriptureText>(
            liveArabicPassage,
          ),
        },
      );
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      await tester.tap(find.text(ReadingPill.languageLabelArabic));
      await pumpReadingFrames(tester, 6);
      expect(h.cubit.state.scripture?.language, ReadingLanguage.arabic);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await letRefreshLand(tester);

      expect(h.readings.forced, <ReadingLanguage>[ReadingLanguage.arabic]);
    });
  });

  group('a pull below the threshold', () {
    testWidgets('asks the port for nothing', (WidgetTester tester) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);
      final int callsBefore = h.readings.calls;

      final TestGesture gesture = await pull(tester, 8);
      await gesture.up();
      await letRefreshLand(tester);

      expect(h.readings.forced, isEmpty);
      expect(h.readings.calls, callsBefore);
    });
  });
}
