import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/domain/reading_focus.dart';
import 'package:evangelion/features/reading/presentation/pages/reading_page.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_app_bar.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_pill.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_quiz_cta.dart';
import 'package:evangelion/features/reading/presentation/widgets/verse_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../support/reading_harness.dart';

void main() {
  group('the column', () {
    testWidgets("five children, in the prototype's source order", (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      expect(find.byType(ReadingAppBar), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ReadingQuizCta), findsOneWidget);
      expect(find.byType(ReadingPill), findsOneWidget);

      final double appBarBottom = tester
          .getBottomRight(find.byType(ReadingAppBar))
          .dy;
      final double versesTop = tester.getTopLeft(find.byType(ListView)).dy;
      final double versesBottom = tester
          .getBottomRight(find.byType(ListView))
          .dy;
      final double ctaTop = tester.getTopLeft(find.byType(ReadingQuizCta)).dy;
      final double ctaBottom = tester
          .getBottomRight(find.byType(ReadingQuizCta))
          .dy;
      final double pillTop = tester.getTopLeft(find.byType(ReadingPill)).dy;

      expect(versesTop, greaterThanOrEqualTo(appBarBottom));
      expect(ctaTop, greaterThanOrEqualTo(versesBottom));
      expect(pillTop, greaterThanOrEqualTo(ctaBottom));

      expect(
        versesBottom - versesTop,
        greaterThan(ctaBottom - ctaTop),
        reason:
            'the verse box absorbs the remaining height; the CTA and the pill '
            'keep their own',
      );
    });
  });

  group('the CTA is gated on a question, not on a passage', () {
    testWidgets('zero questions means no invitation', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness(
        scripture: Right<Failure, ScriptureText>(
          liveEnglishPassageZeroQuestions,
        ),
      );
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      expect(find.byType(ReadingQuizCta), findsNothing);

      expect(find.byType(VerseLine), findsWidgets);
    });
  });

  group('focus mode', () {
    testWidgets(
      'the chrome dims after four idle seconds, and the verses do not',
      (WidgetTester tester) async {
        final ReadingHarness h = readingHarness();
        await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

        final AnimatedOpacity bars = tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(ReadingAppBar),
            matching: find.byType(AnimatedOpacity),
          ),
        );
        expect(
          bars.opacity,
          chromeDimOpacity,
          reason: '`:176` — the app bar dims',
        );

        final Finder firstVerse = find.byType(VerseLine).first;
        final Opacity verse = tester.widget<Opacity>(
          find.descendant(of: firstVerse, matching: find.byType(Opacity)).first,
        );
        expect(
          verse.opacity,
          1,
          reason:
              '`:176` dims three surfaces and the verses are not among them — '
              'the plan records `:177`\'s recolour as the 1.000:1 defect to correct',
        );
      },
    );

    testWidgets('and any pointer press restores the chrome', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      await tester.tap(find.byType(VerseLine).first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 50));

      final AnimatedOpacity bars = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byType(ReadingAppBar),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(
        bars.opacity,
        1,
        reason:
            'the press that selected a verse is also the press that woke the '
            'chrome — `:1290` and `:1385` in one gesture',
      );
    });
  });

  group('the bookmark', () {
    testWidgets('toggles locally and is not persisted', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      final Finder star = find.byType(FourPointedStar);
      expect(star, findsOneWidget);
      final bool litBefore = _bookmarkBorder(tester);

      await tester.tap(star);
      await tester.pump(const Duration(milliseconds: 50));
      expect(_bookmarkBorder(tester), isNot(litBefore));

      await tester.tap(star);
      await tester.pump(const Duration(milliseconds: 50));
      expect(_bookmarkBorder(tester), litBefore, reason: 'a toggle toggles');
    });
  });

  group('the entrance', () {
    testWidgets('the calm branch reveals every verse at once', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness();
      await pumpReading(tester, cubit: h.cubit, disableAnimations: true);

      final List<VerseLine> lines = tester
          .widgetList<VerseLine>(find.byType(VerseLine))
          .toList();

      expect(lines, isNotEmpty);
      for (final VerseLine line in lines) {
        expect(
          line.paint,
          isNot(VersePaint.out),
          reason:
              'every built verse is revealed — the calm branch has no stagger',
        );
      }
    });
  });
}

bool _bookmarkBorder(WidgetTester tester) {
  final DecoratedBox box = tester.widget<DecoratedBox>(
    find
        .ancestor(
          of: find.byType(FourPointedStar),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  final BoxDecoration decoration = box.decoration as BoxDecoration;

  return decoration.border is Border &&
      (decoration.border as Border).top.color !=
          const EvaColors.dark().glassBorder;
}

final ScriptureText liveEnglishPassageZeroQuestions = liveEnglishPassage
    .copyWith(questions: const <Question>[]);
