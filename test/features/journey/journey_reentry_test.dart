library;

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/router/app_router.dart';

import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/features/journey/presentation/pages/journey_page.dart';
import 'package:evangelion/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import 'journey_harness.dart';

Finder _onJourney(Finder matching) =>
    find.descendant(of: find.byType(JourneyPage), matching: matching);

void main() {
  testWidgets('a push/pop re-reads, and the screen shows the NEW answer', (
    WidgetTester tester,
  ) async {
    final JourneyHarness harness = journeyHarness();
    final AppRouter router = await pumpJourney(tester, harness);

    expect(harness.streaks.summaryCalls, 1);
    expect(harness.streaks.historyCalls, 1);
    expect(_onJourney(find.text('41')), findsOneWidget);

    unawaited(router.pushPath(AppRoutes.settings));
    await pumpUntilFound(tester, find.byType(SettingsPage));
    await settleJourney(tester);

    expect(
      harness.streaks.summaryCalls,
      1,
      reason:
          'a covered screen is not stale to a reader — it is stale when it '
          'is uncovered again, and asking while covered would be a request '
          'nobody is waiting for',
    );
    expect(harness.streaks.historyCalls, 1);

    harness.streaks.summaryAnswer = Result<StreakSummary>.of(
      const StreakSummary(
        currentStreak: 7,
        longestStreak: 44,
        lastCompletedDate: '2026-10-18',
        todayStatus: StreakTodayStatus.completed,
        todayCompleted: true,
        todayScheduled: true,
        nextMilestone: 50,
        daysToMilestone: 43,
      ),
    );

    router.pop();
    await pumpUntilGone(tester, find.byType(SettingsPage));
    await settleJourney(tester);

    expect(
      harness.streaks.summaryCalls,
      2,
      reason:
          'the journey re-reads when the reader comes back to it — the shell\'s '
          'route data is what the observer hands `didPopNext` to, and the '
          'observer is ONE instance shared by the root navigator and the shell. '
          'See the file doc.',
    );
    expect(harness.streaks.historyCalls, 2);
    expect(harness.medals.calls, 2);

    expect(
      _onJourney(find.text('7')),
      findsOneWidget,
      reason: 'the hero number is the number the reader came back to check',
    );
    expect(
      _onJourney(find.text('41')),
      findsNothing,
      reason: 'and 41 is what it said when they left',
    );
  });

  testWidgets('and the re-read is the journey\'s own, not a second journey', (
    WidgetTester tester,
  ) async {
    final JourneyHarness harness = journeyHarness();
    final AppRouter router = await pumpJourney(tester, harness);

    unawaited(router.pushPath(AppRoutes.settings));
    await pumpUntilFound(tester, find.byType(SettingsPage));
    await settleJourney(tester);

    router.pop();
    await pumpUntilGone(tester, find.byType(SettingsPage));
    await settleJourney(tester);

    expect(find.byType(JourneyPage), findsOneWidget);
    expect(
      router.stack.map((AutoRoutePage<Object?> page) => page.name),
      <String>[DockShellRoute.name],
    );
    expect(
      harness.streaks.summaryCalls,
      2,
      reason:
          'and the re-read went to the cubit this page holds — the one the '
          'journey is bound to, and not a second journey',
    );
  });
}
