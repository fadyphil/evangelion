library;

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/features/journey/presentation/pages/journey_page.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_account_rows.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_app_bar.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_hero_number.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_medals_strip.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_rings_row.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_section_labels.dart';
import 'package:evangelion/features/leaderboard/presentation/pages/communion_page.dart';
import 'package:evangelion/features/settings/presentation/pages/settings_page.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import '../../support/design_system_harness.dart';
import 'journey_harness.dart';

List<String> _ringTexts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(JourneyRingsRow),
        matching: find.byType(Text),
      ),
    )
    .map((Text text) => text.data ?? '')
    .toList();

Finder _onJourney(Finder matching) =>
    find.descendant(of: find.byType(JourneyPage), matching: matching);

int _activeTab(WidgetTester tester) => TabsRouterScope.of(
  tester.element(find.byType(JourneyPage, skipOffstage: false)),
)!.controller.activeIndex;

void main() {
  group('the loading arm', () {
    testWidgets('shows a spinner, and none of the figures', (
      WidgetTester tester,
    ) async {
      final JourneyHarness harness = journeyHarness(holdSummary: true);
      await pumpJourney(tester, harness);

      expect(
        _onJourney(find.byType(CircularProgressIndicator)),
        findsOneWidget,
      );
      expect(_onJourney(find.byType(ErrorView)), findsNothing);

      expect(_onJourney(find.byType(JourneyHeroNumber)), findsNothing);
      expect(_onJourney(find.byType(JourneyRingsRow)), findsNothing);
      expect(_onJourney(find.byType(JourneyMedalsStrip)), findsNothing);
      expect(_onJourney(find.text('Ana Silva')), findsNothing);
      expect(_onJourney(find.text('41')), findsNothing);
    });
  });

  group('the ready arm', () {
    testWidgets('the orb carries the reader\'s own monogram', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      final SealMonogram orb = tester.widget<SealMonogram>(
        find.byType(SealMonogram),
      );
      expect(orb.letter, 'AS');
      expect(orb.letter, isNot('M'));

      expect(orb.size, 74);
    });

    testWidgets('the orb follows the session, and not a constant', (
      WidgetTester tester,
    ) async {
      final JourneyHarness harness = journeyHarness(
        session: Result<AuthSession>.of(
          AuthSession(
            userId: '22222222-2222-2222-2222-222222222222',
            displayName: 'David Mina',
            email: 'david@example.com',
            initials: 'DM',
            createdAt: DateTime.utc(2026, 10, 18),
          ),
        ),
      );
      await pumpJourney(tester, harness);

      final SealMonogram orb = tester.widget<SealMonogram>(
        find.byType(SealMonogram),
      );
      expect(orb.letter, 'DM');
      expect(_onJourney(find.text('David Mina')), findsOneWidget);
      expect(_onJourney(find.text('Ana Silva')), findsNothing);
    });

    testWidgets('the name and the role line are on screen', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(_onJourney(find.text('Ana Silva')), findsOneWidget);

      expect(_onJourney(find.text('SCRIBE · LEVEL 7')), findsOneWidget);
    });

    testWidgets('the hero number is the real streak', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(_onJourney(find.text('41')), findsOneWidget);
      expect(
        _onJourney(find.text('12')),
        findsNothing,
        reason:
            'the prototype\'s literal is not this client\'s number, and a '
            'fixture that carried it would pass against the fiction',
      );
    });
  });

  group('the figures on screen', () {
    testWidgets('the three rings carry the derived numbers', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(_ringTexts(tester), <String>[
        '50%',
        'VERSES',
        '25',
        'QUIZZES',
        '84%',
        'ACCURACY',
      ]);
    });

    testWidgets('the count ring is a count and carries no percent sign', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(_onJourney(find.text('25')), findsOneWidget);
      expect(_onJourney(find.text('25%')), findsNothing);
    });

    testWidgets('the sky line carries both counts', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(
        _onJourney(
          find.text(
            'SKY · 17 STARS LIT · 1 CONSTELLATIONS',
            findRichText: true,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'the medals label carries the count and the four tiles follow',
      (WidgetTester tester) async {
        await pumpJourney(tester, journeyHarness());

        expect(_onJourney(find.byType(JourneyMedalsLabel)), findsOneWidget);
        expect(_onJourney(find.text('MEDALS')), findsOneWidget);
        expect(_onJourney(find.text('4 / 12')), findsOneWidget);

        final JourneyMedalsStrip strip = tester.widget<JourneyMedalsStrip>(
          find.byType(JourneyMedalsStrip),
        );
        expect(strip.tiles, hasLength(4));
        expect(_onJourney(find.text('FIRST LIGHT')), findsOneWidget);
        expect(_onJourney(find.text('PSALMIST')), findsOneWidget);
        expect(_onJourney(find.text('STREAK ×7')), findsOneWidget);

        await tester.drag(
          find.byType(JourneyMedalsStrip),
          const Offset(-300, 0),
        );
        await settleJourney(tester);
        expect(_onJourney(find.text('JOHN')), findsOneWidget);
      },
    );

    testWidgets('the four account rows are on screen', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(_onJourney(find.byType(JourneyAccountRows)), findsOneWidget);
      expect(_onJourney(find.text('The Communion')), findsOneWidget);
      expect(_onJourney(find.text('Settings')), findsOneWidget);
      expect(_onJourney(find.text('Share progress')), findsOneWidget);
      expect(_onJourney(find.text('Reading plans')), findsOneWidget);

      expect(_onJourney(find.text('ACCOUNT')), findsOneWidget);
    });
  });

  group('the Arabic arm', () {
    testWidgets('the rings read Arabic-Indic digits and the Arabic sign', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness(), locale: const Locale('ar'));

      expect(_ringTexts(tester), <String>[
        '٥٠٪',
        'آيات',
        '٢٥',
        'اختبارات',
        '٨٤٪',
        'دقة',
      ]);

      expect(
        _ringTexts(tester).where((String text) => text.contains('%')),
        isEmpty,
      );
    });

    testWidgets('the hero and the sky counts read Arabic-Indic', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness(), locale: const Locale('ar'));

      expect(_onJourney(find.text('٤١')), findsOneWidget);
      expect(
        _onJourney(
          find.text('سماء · ١٧ نجوم مضاءة · ١ أبراج', findRichText: true),
        ),
        findsOneWidget,
      );
    });
  });

  group('the account rows', () {
    testWidgets('the Communion row switches to the board tab', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpJourney(tester, journeyHarness());

      await _tapRow(tester, 'The Communion');
      await pumpUntilFound(tester, find.byType(CommunionPage));

      expect(_activeTab(tester), DockTabs.communion);
      expect(find.byType(CommunionPage), findsOneWidget);
      expect(
        router.stack.map((AutoRoutePage<Object?> page) => page.name),
        <String>[DockShellRoute.name],
        reason:
            'one shell, and no second one: the board is a tab of it, not a '
            'pushed route',
      );
    });

    testWidgets('the Settings row reaches /settings', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpJourney(tester, journeyHarness());

      await _tapRow(tester, 'Settings');
      await pumpUntilFound(tester, find.byType(SettingsPage));

      expect(router.stack.last.name, 'SettingsRoute');
      expect(find.byType(SettingsPage), findsOneWidget);
    });

    testWidgets('the two dead rows do not navigate', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpJourney(tester, journeyHarness());
      final int before = router.stack.length;

      await _tapRow(tester, 'Share progress');
      await settleJourney(tester);
      expect(router.stack.length, before);
      expect(_activeTab(tester), DockTabs.journey);

      await _tapRow(tester, 'Reading plans');
      await settleJourney(tester);
      expect(router.stack.length, before);
      expect(_activeTab(tester), DockTabs.journey);

      await _tapRow(tester, 'The Communion');
      await pumpUntilFound(tester, find.byType(CommunionPage));
      expect(router.stack.length, before, reason: 'a tab switch, not a push');
      expect(_activeTab(tester), DockTabs.communion);
    });

    testWidgets('the two dead rows say why they cannot be pressed', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      expect(
        _onJourney(
          find.bySemanticsLabel('Share progress — unavailable in this build'),
        ),
        findsOneWidget,
      );
      expect(
        _onJourney(
          find.bySemanticsLabel('Reading plans — unavailable in this build'),
        ),
        findsOneWidget,
      );

      expect(_onJourney(find.text('Share progress')), findsOneWidget);
      expect(
        _onJourney(find.text('Share progress — unavailable in this build')),
        findsNothing,
      );
    });

    testWidgets('a dead row offers no tap at all', (WidgetTester tester) async {
      await pumpJourney(tester, journeyHarness());

      final List<String> tappable = nodesOffering(tester, SemanticsAction.tap)
          .map((SemanticsData data) => data.label)
          .where((String label) => label.isNotEmpty)
          .toList();

      expect(tappable, contains('The Communion'));
      expect(tappable, contains('Settings'));
      expect(
        tappable.any((String label) => label.startsWith('Share progress')),
        isFalse,
      );
      expect(
        tappable.any((String label) => label.startsWith('Reading plans')),
        isFalse,
      );
    });
  });

  group('the failure arm', () {
    testWidgets('a failed read renders the error view with its message', (
      WidgetTester tester,
    ) async {
      final JourneyHarness harness = journeyHarness(
        summary: const Left<Failure, StreakSummary>(journeyFailure),
      );
      await pumpJourney(tester, harness);

      final ErrorView view = tester.widget<ErrorView>(
        _onJourney(find.byType(ErrorView)),
      );
      expect(view.message, contains('Could not reach the server.'));

      expect(_onJourney(find.byType(JourneyHeroNumber)), findsNothing);
      expect(_onJourney(find.byType(JourneyRingsRow)), findsNothing);
    });

    testWidgets('the retry control is live and asks for the reads again', (
      WidgetTester tester,
    ) async {
      final JourneyHarness harness = journeyHarness(
        summary: const Left<Failure, StreakSummary>(journeyFailure),
      );
      await pumpJourney(tester, harness);

      expect(harness.streaks.summaryCalls, 1);
      expect(harness.streaks.historyCalls, 1);
      expect(harness.medals.calls, 1);

      await tester.tap(
        _onJourney(find.text(AppLocalizationsEn().journeyRetry)),
      );
      await settleJourney(tester);

      expect(harness.streaks.summaryCalls, 2);
      expect(harness.streaks.historyCalls, 2);
      expect(harness.medals.calls, 2);

      expect(_onJourney(find.byType(ErrorView)), findsOneWidget);
    });

    testWidgets('a retry that succeeds leaves the failed arm', (
      WidgetTester tester,
    ) async {
      final JourneyHarness harness = journeyHarness(
        summary: const Left<Failure, StreakSummary>(journeyFailure),
      );
      await pumpJourney(tester, harness);
      expect(_onJourney(find.byType(ErrorView)), findsOneWidget);

      harness.streaks.summaryAnswer = Result<StreakSummary>.of(journeySummary);
      await tester.tap(
        _onJourney(find.text(AppLocalizationsEn().journeyRetry)),
      );
      await settleJourney(tester);

      expect(_onJourney(find.byType(ErrorView)), findsNothing);
      expect(_onJourney(find.text('41')), findsOneWidget);
    });
  });

  group('the leading space', () {
    testWidgets('the journey has no way back, and does not need one', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpJourney(tester, journeyHarness());

      expect(
        find.descendant(
          of: find.byType(JourneyAppBar),
          matching: find.byIcon(Icons.arrow_back_ios_new),
        ),
        findsNothing,
      );

      expect(_activeTab(tester), DockTabs.journey);
      expect(
        router.stack.map((AutoRoutePage<Object?> page) => page.name),
        <String>[DockShellRoute.name],
        reason:
            'the journey is a tab of the shell, so the root stack carries the '
            'shell and not a journey route pushed over it',
      );
    });
  });

  group('the app bar', () {
    testWidgets('names its two controls, and there is no back control', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      final Finder bar = find.byType(JourneyAppBar);

      expect(
        find.descendant(
          of: bar,
          matching: find.bySemanticsLabel('The Communion'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.bySemanticsLabel('Settings')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.bySemanticsLabel('Back')),
        findsNothing,
      );

      expect(_onJourney(find.text('Journey')), findsOneWidget);
    });

    testWidgets('every control is reachable by keyboard and rings', (
      WidgetTester tester,
    ) async {
      await pumpJourney(tester, journeyHarness());

      for (final String label in <String>['The Communion', 'Settings']) {
        final Finder target = find.descendant(
          of: find.byType(JourneyAppBar),
          matching: find.bySemanticsLabel(label),
        );

        await tabUntilFocused(tester, target, maxTabs: 40);
        expect(
          renderedBorders(tester, target),
          contains(evaFocusRingBorder(const EvaColors.dark())),
          reason: '§14 — "$label" took focus but painted no ring.',
        );
      }
    });
  });
}

Future<void> _tapRow(WidgetTester tester, String title) async {
  final Finder row = _onJourney(find.text(title));
  await tester.ensureVisible(row);
  await settleJourney(tester);
  await tester.tap(row);
  await settleJourney(tester);
}
