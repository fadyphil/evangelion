import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/presentation/reading_l10n.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_pill.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/arabic_typography_gate.dart';
import '../../../../support/reading_harness.dart';

void main() {
  final AppLocalizations ar = AppLocalizationsAr();

  List<String> arabicRuns() => <String>[
    liveArabicPassage.reference,

    ar.crumbMeta(
      category: '${liveArabicPassage.verses.first.bookNumber}',
      verses: liveArabicPassage.verses.length,
    ),

    for (final Verse verse in liveArabicPassage.verses)
      '${ar.digits(verse.number)} ',

    for (final Verse verse in liveArabicPassage.verses) verse.text,

    ar.quizCaption(liveArabicPassage.questionCount),

    ReadingPill.languageLabelArabic,
    ar.readingListen,
  ];

  testWidgets(
    'the Arabic arm renders every run it declares, in the Arabic face',
    (WidgetTester tester) async {
      final ReadingHarness h = readingHarness(
        scripture: const Right<Failure, ScriptureText>(liveArabicPassage),
      );
      await pumpReading(tester, cubit: h.cubit, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/reading',
        expectedArabic: arabicRuns(),
      );
      await expectNoTofuInAnyRun(tester, screen: '/reading');
    },
  );

  testWidgets('and the English arm renders Arabic in exactly one run', (
    WidgetTester tester,
  ) async {
    final ReadingHarness h = readingHarness();
    await pumpReading(tester, cubit: h.cubit);

    await expectArabicTypography(
      tester,
      screen: '/reading',
      expectedArabic: <String>[ReadingPill.languageLabelArabic],
    );
  });
}
