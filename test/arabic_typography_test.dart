library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/core/common/app_config.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/arabic_digits.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/navigation/auth_status.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:evangelion/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:evangelion/features/auth/domain/login_credentials.dart';
import 'package:evangelion/features/auth/domain/usecases/get_current_session.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_in.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_out.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/dock/presentation/widgets/lumen_dock.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/journey/data/datasources/medal_local_data_source.dart';
import 'package:evangelion/features/journey/data/repositories/medal_repository_impl.dart';
import 'package:evangelion/features/journey/domain/journey_rings.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:evangelion/features/journey/presentation/bloc/journey_cubit.dart';
import 'package:evangelion/features/journey/presentation/journey_l10n.dart';
import 'package:evangelion/features/journey/presentation/pages/journey_page.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_account_rows.dart';
import 'package:evangelion/features/leaderboard/data/datasources/cheer_local_data_source.dart';
import 'package:evangelion/features/leaderboard/data/repositories/local_cheer_repository.dart';
import 'package:evangelion/features/leaderboard/domain/leaderboard_ranking.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/get_board_reader_session.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:evangelion/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:evangelion/features/leaderboard/presentation/pages/communion_page.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_countdown_line.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/features/quiz/presentation/quiz_l10n.dart';
import 'package:evangelion/features/quiz/presentation/result_l10n.dart';
import 'package:evangelion/features/quiz/presentation/widgets/quiz_option_card.dart';
import 'package:evangelion/features/reading/presentation/reading_l10n.dart';
import 'package:evangelion/features/reading/presentation/widgets/reading_pill.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/presentation/cubit/question_authoring_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/schedule_reading_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/servant_report_cubit.dart';
import 'package:evangelion/features/servant/presentation/pages/question_authoring_page.dart';
import 'package:evangelion/features/servant/presentation/pages/schedule_reading_page.dart';
import 'package:evangelion/features/servant/presentation/pages/servant_home_page.dart';
import 'package:evangelion/features/servant/presentation/pages/servant_report_page.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/settings_l10n.dart';
import 'package:evangelion/features/settings/presentation/workshop_logic.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'features/servant/presentation/servant_harness.dart';
import 'support/arabic_typography_gate.dart';
import 'support/contract_payloads.dart';
import 'support/design_system_harness.dart';
import 'support/font_coverage.dart';
import 'support/home_harness.dart' hide CountingReadingRepository;
import 'support/login_harness.dart';
import 'support/quiz_harness.dart';
import 'support/reading_harness.dart';
import 'support/settings_harness.dart';

final DateTime fixedServantToday = DateTime(2026, 10, 21);

void main() {
  group('`/` — the home screen', () {
    final AppLocalizations ar = AppLocalizationsAr();

    List<String> sharedRuns({required bool reading}) => <String>[
      ar.greetingWord(GreetingPeriod.morning),
      ar.peaceWith(firstNameOf('David Mina')),

      ar.digits(0),
      ar.homeDays,

      if (reading) '${ar.homeVerseOfTheDay} · ',
      if (reading) liveArabicScripture.reference,
      if (reading) liveArabicScripture.verses.first.textClean!,

      '${ar.homeLastLight} · ',
      liveStreakHistoryEntry.referenceAr,
      ar.homeResumeHint,

      ar.homeSelah,
      ar.homeTheLibrary,
      ar.scrollsOpen(scrolls: 6, open: 4),
    ];

    List<String> builtBookRuns() => <String>[
      'المزامير',
      '${ar.homeCategoryPoetry} · ${ar.verseCount(6)}',
      'يوحنا',
      '${ar.homeCategoryGospel} · ${ar.verseCount(5)}',
    ];

    testWidgets('the Arabic arm, with the live Arabic payload', (
      WidgetTester tester,
    ) async {
      final HomeHarness h = harness(
        reading: const Right<Failure, ScriptureText>(liveArabicScripture),
      );
      await pumpHome(tester, bloc: h.bloc, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/',
        expectedArabic: <String>[
          ...sharedRuns(reading: true),
          ...builtBookRuns(),
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/');
    });

    testWidgets('and the chip\'s numeral is in Amiri, not the scripture face', (
      WidgetTester tester,
    ) async {
      final HomeHarness h = harness(
        reading: const Right<Failure, ScriptureText>(liveArabicScripture),
      );
      await pumpHome(tester, bloc: h.bloc, locale: const Locale('ar'));

      expect(
        familyOfText(tester, ar.digits(0)),
        EvaTypography.arabicFamily,
        reason:
            'Arabic-Indic digits are Arabic script, and EB Garamond has '
            'zero Arabic glyphs — the prototype only escapes this because a '
            'browser falls back per character',
      );
    });

    testWidgets('and the same screen in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      final HomeHarness h = harness();
      await pumpHome(tester, bloc: h.bloc);
      await _expectNoArabic(tester, '/');
    });

    testWidgets(
      'the EMPTY last light replaces its two runs with one sentence',
      (WidgetTester tester) async {
        final HomeHarness h = harness(
          reading: const Right<Failure, ScriptureText>(liveArabicScripture),
          history: const Right<Failure, List<StreakHistoryEntry>>(
            <StreakHistoryEntry>[],
          ),
        );
        await pumpHome(tester, bloc: h.bloc, locale: const Locale('ar'));

        await expectArabicTypography(
          tester,
          screen: '/',
          expectedArabic: <String>[
            ...sharedRuns(reading: true)
                .where((String run) => run != ar.homeResumeHint),
            ...builtBookRuns(),
            ar.homeNoLight,
          ],
        );
      },
    );

    testWidgets('the FAILED reading is gated on its own list, and its '
        '`Failure.message` renders in the ambient arm', (
      WidgetTester tester,
    ) async {
      final HomeHarness h = harness(
        reading: const Left<Failure, ScriptureText>(homeReadingFailure),
        streak: const Right<Failure, StreakSummary>(liveStreakSummary),
      );
      await pumpHome(tester, bloc: h.bloc, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/',
        expectedArabic: <String>[
          ...sharedRuns(reading: false),
          ...builtBookRuns(),

          ar.homeRetry,
        ],
      );
      expect(
        familyOfText(tester, homeReadingFailure.message),
        EvaTypography.arabicFamily,
        reason:
            'the message is the SERVER\'s string, and the ambient arm decides '
            'the family it renders in — the same rule `retryLabelFamily` '
            'records for the retry label',
      );
    });
  });

  group('`/login`', () {
    final AppLocalizations ar = AppLocalizationsAr();
    final List<String> arabic = <String>[
      ar.authEmailHint,
      ar.authPasswordHint,
      ar.authEnterTheWord,

      ar.authRoleKid,
      ar.authRoleServant,
      ar.authRoleAdmin,
    ];

    testWidgets('the Arabic arm, on the empty form', (
      WidgetTester tester,
    ) async {
      await pumpLogin(tester, bloc: _authBloc(), locale: const Locale('ar'));
      await expectArabicTypography(
        tester,
        screen: '/login',
        expectedArabic: arabic,
      );
      await expectNoTofuInAnyRun(tester, screen: '/login');
    });

    testWidgets('the field validator\'s error is localized now, and the gap '
        'this gate used to pin is closed', (WidgetTester tester) async {
      await pumpLogin(tester, bloc: _authBloc(), locale: const Locale('ar'));
      await tester.enterText(find.byType(TextField).at(1), 'abc');
      await tester.pump();

      expect(
        familyOfText(tester, ar.authPasswordTooShort),
        EvaTypography.arabicFamily,
        reason:
            'the field\'s error line must take the ambient arm\'s face, '
            'because the sentence is Arabic on this arm',
      );

      expect(
        kShortPasswordMessage,
        'password too short',
        reason:
            'the domain\'s log-canonical copy is the redesign\'s own wording '
            '(`redesign.html:976`); the reader\'s sentence lives in the ARB, '
            'not here',
      );

      await expectArabicTypography(
        tester,
        screen: '/login',
        expectedArabic: <String>[
          ar.authEmailHint,
          ar.authEnterTheWord,
          ar.authPasswordTooShort,

          ar.authRoleKid,
          ar.authRoleServant,
          ar.authRoleAdmin,
        ],
      );
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await pumpLogin(tester, bloc: _authBloc());
      await _expectNoArabic(tester, '/login');
    });
  });

  group('`/reading`', () {
    final AppLocalizations ar = AppLocalizationsAr();
    final List<String> arabic = <String>[
      ar.crumbMeta(
        category: '${liveArabicPassage.verses.first.bookNumber}',
        verses: liveArabicPassage.verses.length,
      ),

      liveArabicPassage.reference,

      for (final Verse verse in liveArabicPassage.verses) verse.text,

      ar.quizCaption(liveArabicPassage.questionCount),

      ReadingPill.languageLabelArabic,

      ar.readingListen,

      for (int i = 0; i < liveArabicPassage.verses.length; i++)
        '${ar.digits(liveArabicPassage.verses[i].number)} ',
    ];

    testWidgets('the Arabic arm, with the live Arabic passage', (
      WidgetTester tester,
    ) async {
      final ReadingHarness h = readingHarness(
        scripture: const Right<Failure, ScriptureText>(liveArabicPassage),
      );
      await pumpReading(tester, cubit: h.cubit, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/reading',
        expectedArabic: arabic,
      );
      await expectNoTofuInAnyRun(tester, screen: '/reading');
    });

    testWidgets(
      'the pill\'s four labels are gated, and one of them is Arabic',
      (WidgetTester tester) async {
        final ReadingHarness h = readingHarness(
          scripture: const Right<Failure, ScriptureText>(liveArabicPassage),
        );
        await pumpReading(tester, cubit: h.cubit, locale: const Locale('ar'));

        await expectArabicTypography(
          tester,
          screen: '/reading',
          expectedArabic: <String>[...arabic],
        );
      },
    );
    testWidgets(
      'and in English renders Arabic in exactly ONE place — the dial',
      (WidgetTester tester) async {
        final ReadingHarness h = readingHarness();
        await pumpReading(tester, cubit: h.cubit);

        final List<RenderedRun> arabic = await arabicRuns(tester);
        expect(
          arabic.map((RenderedRun r) => r.label).toSet(),
          <String>{ReadingPill.languageLabelArabic},
          reason:
              'the English arm must render exactly one Arabic run — the dial\'s own '
              'Arabic option — and no more. A second one is a string that leaked '
              'across the arms, and this is where it is cheapest to find.',
        );

        expect(arabic.single.family, EvaTypography.arabicFamily);
      },
    );
  });

  group('`/quiz`', () {
    final AppLocalizations ar = AppLocalizationsAr();
    final List<String> arabic = <String>[
      ar.quizCrumb(liveArabicQuizPassage.reference),

      ar.digits(0),

      liveArabicQuestion.prompt,

      ...liveArabicQuestion.options.values,
    ];

    testWidgets('the Arabic arm, with the live Arabic question', (
      WidgetTester tester,
    ) async {
      final QuizBloc bloc = quizBloc(
        const Right<Failure, ScriptureText>(liveArabicQuizPassage),
      );
      await pumpQuiz(tester, bloc: bloc, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/quiz',

        expectedArabic: <String>[...arabic, ar.quizCheckAnswer],
      );
    });

    testWidgets('and the GRADED card is gated too', (
      WidgetTester tester,
    ) async {
      final ({QuizBloc bloc, CountingReadingRepository readings}) fixture =
          quizBlocWith(
            const Right<Failure, ScriptureText>(liveArabicQuizPassage),
          );
      await pumpQuiz(tester, bloc: fixture.bloc, locale: const Locale('ar'));

      await tester.tap(find.text(liveArabicQuestion.options['A']!));
      await pumpQuizFrames(tester, 2);
      await tester.tap(find.text(ar.quizCheckAnswer));
      await pumpQuizFrames(tester, 4);

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is QuizOptionCard &&
              widget.state == QuizOptionState.correct,
        ),
        findsOneWidget,
      );
      await expectArabicTypography(
        tester,
        screen: '/quiz',

        expectedArabic: <String>[
          ...arabic.where((String run) => run != ar.digits(0)),
          ar.digits(contractSubmitAnswerFixture.pointsEarned),
          ar.quizSeeResults,
        ],
      );
    });

    testWidgets('and the EMPTY state is gated too', (
      WidgetTester tester,
    ) async {
      final QuizBloc bloc = quizBloc(
        const Right<Failure, ScriptureText>(arabicQuizPassageWithoutQuestions),
      );
      await pumpQuiz(tester, bloc: bloc, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/quiz (empty)',

        expectedArabic: <String>[
          ar.quizNoQuestionsTitle,
          ar.quizNoQuestionsMessage,
        ],
      );
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      final QuizBloc bloc = quizBloc(
        const Right<Failure, ScriptureText>(liveEnglishQuizPassage),
      );
      await pumpQuiz(tester, bloc: bloc);
      await _expectNoArabic(tester, '/quiz');
    });
  });

  group('`/result`', () {
    final AppLocalizations ar = AppLocalizationsAr();
    final List<String> arabic = <String>[
      ar.resultCompleteMessage,

      ar.streakLabelFor(current: 4, longest: 6),

      ar.resultThisAnswer,
      ar.resultBestRun,

      ar.resultTotalCaption(40),
      ar.resultReflectAgain,
      ar.resultBackHome,

      arabicIndicDigits(40),
      arabicIndicDigits(10),
      arabicIndicDigits(6),
    ];

    testWidgets('the Arabic arm, with the live-shaped submit response', (
      WidgetTester tester,
    ) async {
      await pumpResult(
        tester,
        locale: const Locale('ar'),
        result: const SubmitResult(
          questionId: 'question-group-3',
          isCorrect: true,
          pointsEarned: 10,
          currentTotalPoints: 40,
          currentStreak: 4,
          longestStreak: 6,
          readingCompleted: true,
        ),
      );

      await expectArabicTypography(
        tester,
        screen: '/result',
        expectedArabic: arabic,
      );
    });

    testWidgets('the WRONG arm, where every number is `٠`', (
      WidgetTester tester,
    ) async {
      const SubmitResult wrong = SubmitResult(
        questionId: 'question-group-3',
        isCorrect: false,
        pointsEarned: 0,
        currentTotalPoints: 0,
        currentStreak: 0,
        longestStreak: 0,
        readingCompleted: false,
      );
      await pumpResult(tester, locale: const Locale('ar'), result: wrong);

      await expectArabicTypography(
        tester,
        screen: '/result (wrong)',
        expectedArabic: <String>[
          ar.resultIncorrectMessage,

          arabicIndicDigits(0),

          ar.resultTotalCaption(0),

          ar.streakLabelFor(current: 0, longest: 0),

          ar.resultThisAnswer,
          ar.resultBestRun,

          ar.resultReflectAgain,
          ar.resultBackHome,
        ],
      );
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await pumpResult(
        tester,
        result: const SubmitResult(
          questionId: 'question-group-3',
          isCorrect: true,
          pointsEarned: 10,
          currentTotalPoints: 40,
          currentStreak: 4,
          longestStreak: 6,
          readingCompleted: true,
        ),
      );
      await _expectNoArabic(tester, '/result');
    });
  });

  group('`/settings` — the Workshop', () {
    final AppLocalizations ar = AppLocalizationsAr();

    final List<String> arabic = <String>[
      ar.settingsTitle,
      ar.settingsBack,

      ar.settingsWsLang,

      ar.languageLabelFor(ReadingLanguage.english),
      ar.languageLabelFor(ReadingLanguage.arabic),

      ar.settingsThemeGroup,
      ar.settingsDaylight,

      ar.settingsWsLight,
      ar.settingsShaderEngine,
      ar.settingsCurtainShape,

      ar.settingsCurtainTop,
      ar.settingsCurtainBottom,
      ar.settingsCurtainSides,
      ar.settingsCurtainShafts,
      ar.settingsReach,
      ar.settingsBrightness,
      ar.settingsTouchGlow,
      ar.settingsHue,
      ar.settingsMultichromeMelt,
      ar.settingsRayCombing,
      ar.settingsWhiteCores,
      ar.settingsDotVeil,

      ar.settingsRitualGroup,
      ar.settingsFocusDelay,
      ar.settingsSelahLength,
      ar.settingsBreathGuide,
      ar.settingsVespersAutoDim,
      ar.settingsReduceMotion,
      ar.settingsCalmMotion,
      ar.settingsHaptics,

      ar.settingsCommunionGroup,
      ar.settingsVeilWitnesses,
      ar.settingsShowPodium,
      ar.settingsTypeSize,

      kPreviewTextArabic,
      ar.settingsRestoreDefaults,

      ar.settingsAbout,
      ar.settingsShaders,
      ar.settingsTokens,

      ar.settingsDecreaseFontSize,
      ar.settingsIncreaseFontSize,
    ];

    testWidgets('the Arabic arm, on the Workshop', (WidgetTester tester) async {
      await pumpSettings(
        tester,
        locale: const Locale('ar'),
        size: _settingsWholeScreenSurface,
      );
      _expectTheWholeScreenIsOnTheSurface(
        tester,
        restoreRowTitle: ar.settingsRestoreDefaults,
      );

      await expectArabicTypography(
        tester,
        screen: '/settings',
        expectedArabic: arabic,
      );
      await _expectSettingsTofuFree(tester, screen: '/settings');

      expect(
        ar.settingsWsLang.runes.where((int rune) => rune < 0x80),
        isEmpty,
        reason:
            'the Arabic arm\'s value for the language group\'s header is the '
            'prototype\'s first half only. A bilingual value would carry Latin '
            'script here — and it would carry Arabic script in the English '
            'arm, which `app_localizations_test.dart` forbids outright.',
      );
    });

    testWidgets('and the eleven literals the screen paints are on this arm', (
      WidgetTester tester,
    ) async {
      await pumpSettings(
        tester,
        locale: const Locale('ar'),
        size: _settingsWholeScreenSurface,
      );
      _expectTheWholeScreenIsOnTheSurface(
        tester,
        restoreRowTitle: ar.settingsRestoreDefaults,
      );

      final Map<String, String> families = <String, String>{
        for (final RenderedRun run in await renderedRuns(tester))
          run.label: run.family,
      };

      expect(
        find.text(AppConfig.appVersion),
        findsOneWidget,
        reason:
            'the chip carries the app\'s real version, not the design system\'s '
            '`v1.2` — a reader looking at a version chip wants the version of '
            'the app they are holding.',
      );
      expect(
        families[AppConfig.appVersion],
        EvaTypography.arabicFamily,
        reason:
            'the chip is a `.mono` run (`:642`, `:30`), and under RTL it is in '
            'the ambient arm\'s face.',
      );

      for (final String value in <String>[kShadersVersion, kTokensVersion]) {
        expect(
          find.text(value),
          findsOneWidget,
          reason:
              '`$value` is the prototype\'s own literal for the design system\'s '
              'version, and the row says so rather than claiming it is this '
              'client\'s.',
        );
        expect(
          families[value],
          EvaTypography.arabicFamily,
          reason:
              'the `.ar` style (`:421`) is a mono run, and under RTL it is in the '
              'ambient arm\'s face.',
        );
      }

      expect(
        find.text(kRestoreGlyph),
        findsOneWidget,
        reason: 'the restore row carries the prototype\'s own `↺` (`:695`).',
      );
      expect(
        families[kRestoreGlyph],
        EvaTypography.arabicFamily,
        reason:
            'the arrow is painted in the ambient arm\'s face, and the **glyph** '
            'is drawn by the fallback — which is the next assertion.',
      );
      expect(
        tester.widget<Text>(find.text(kRestoreGlyph)).style?.fontFamilyFallback,
        contains(EvaTypography.uiFamily),
        reason:
            'U+21BA is in **no** bundled mono or scripture face — measured, it is '
            'in `Inter` and `IBMPlexSansArabic` alone — so the row declares '
            '`fontFamilyFallback: [Inter]` and the engine draws the arrow out of '
            'it. A row that lost the fallback would render a tofu box, and this '
            'is the assertion that says so.',
      );
      expect(
        familyCovers(EvaTypography.uiFamily, <int>[0x21BA]),
        isTrue,
        reason:
            'the fallback family has to carry the arrow, or the fallback is a '
            'fiction.',
      );
      expect(
        familyCovers(EvaTypography.arabicFamily, <int>[0x21BA]),
        isFalse,
        reason:
            'and the primary family has **not** to carry it — otherwise the '
            'fallback would be decoration and this row would be measuring '
            'nothing.',
      );

      final Iterable<Transform> mirrors = tester.widgetList<Transform>(
        find.ancestor(
          of: find.text(kRestoreGlyph),
          matching: find.byType(Transform),
        ),
      );
      expect(
        mirrors.any((Transform mirror) => mirror.transform.entry(0, 0) < 0),
        isTrue,
        reason:
            'the arrow is the prototype\'s `.srow .ar` span (`:695`), and `:138` '
            'mirrors it under RTL. A scale of +1 would draw it pointing the '
            'wrong way.',
      );
    });

    testWidgets('and the FAILURE notice is two more runs', (
      WidgetTester tester,
    ) async {
      final SettingsCubit failing = SettingsCubit(
        getSettings: const GetSettings(
          FailingSettingsRepository(
            Failure(
              kind: FailureKind.storage,
              message: 'the preferences could not be reached',
            ),
          ),
        ),
        updateSettings: const UpdateSettings(
          FailingSettingsRepository(
            Failure(
              kind: FailureKind.storage,
              message: 'the preferences could not be reached',
            ),
          ),
        ),
      );
      addTearDown(failing.close);

      await pumpSettings(
        tester,
        cubit: failing,
        locale: const Locale('ar'),
        size: _settingsWholeScreenSurface,
      );
      _expectTheWholeScreenIsOnTheSurface(
        tester,
        restoreRowTitle: ar.settingsRestoreDefaults,
      );

      expect(
        find.text(ar.settingsPreferencesUnavailable),
        findsOneWidget,
        reason:
            'the notice is on the screen — a failure that showed no sentence '
            'would leave the reader with twenty-nine controls and no word '
            'about what went wrong.',
      );

      await expectArabicTypography(
        tester,
        screen: '/settings (failure notice)',

        expectedArabic: <String>[
          ...arabic,
          ar.settingsPreferencesUnavailable,
          ar.settingsRetry,
        ],
      );
      await _expectSettingsTofuFree(
        tester,
        screen: '/settings (failure notice)',
      );
    });

    testWidgets('and the RESTORE TOAST is a run of its own', (
      WidgetTester tester,
    ) async {
      await pumpSettings(
        tester,
        locale: const Locale('ar'),
        size: _settingsWholeScreenSurface,
      );
      _expectTheWholeScreenIsOnTheSurface(
        tester,
        restoreRowTitle: ar.settingsRestoreDefaults,
      );

      await tester.tap(find.text(ar.settingsRestoreDefaults));
      for (int frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(
        find.text(ar.settingsRestored),
        findsOneWidget,
        reason:
            'the toast is up — a restore that raised no confirmation would leave '
            'a reader with twenty-three changed values and no word about them.',
      );
      expect(
        tester
            .widget<Text>(find.text(ar.settingsRestored))
            .style
            ?.fontFamilyFallback,
        contains(EvaTypography.uiFamily),
        reason:
            'the toast\'s own message carries the arrow, and the arrow is in no '
            'bundled mono or scripture face — the toast declares the same '
            '`fontFamilyFallback: [Inter]` the restore row does.',
      );

      await expectArabicTypography(
        tester,
        screen: '/settings (restore toast)',

        expectedArabic: <String>[...arabic, ar.settingsRestored],
      );
      await _expectSettingsTofuFree(
        tester,
        screen: '/settings (restore toast)',
      );
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester, size: _settingsWholeScreenSurface);
      _expectTheWholeScreenIsOnTheSurface(
        tester,
        restoreRowTitle: AppLocalizationsEn().settingsRestoreDefaults,
      );

      await _expectNoArabic(tester, '/settings');
      await _expectSettingsTofuFree(tester, screen: '/settings (en)');
    });
  });

  group('`/communion` — the cohort\'s board', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, on the ready board', (
      WidgetTester tester,
    ) async {
      await _pumpCommunion(tester, _communionBoard, locale: const Locale('ar'));
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion',
        expectedArabic: _communionRuns(
          ar,
          metric: LeaderboardMetric.light,
          veiled: false,
          ranked: true,
          backTooltip: back,
        ),
      );

      await expectNoTofuInAnyRun(tester, screen: '/communion');
    });

    testWidgets('and the VEIL replaces every name but the reader\'s', (
      WidgetTester tester,
    ) async {
      await _pumpCommunion(
        tester,
        _communionBoard,
        locale: const Locale('ar'),
        veiled: true,
      );
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion (veiled)',
        expectedArabic: _communionRuns(
          ar,
          metric: LeaderboardMetric.light,
          veiled: true,
          ranked: true,
          backTooltip: back,
        ),
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (veiled)');
    });

    testWidgets('and the STREAKS metric swaps the two numbers and drops the '
        'pass hint', (WidgetTester tester) async {
      await _pumpCommunion(
        tester,
        _communionBoard,
        locale: const Locale('ar'),
        metric: LeaderboardMetric.streaks,
      );
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion (streaks)',
        expectedArabic: _communionRuns(
          ar,
          metric: LeaderboardMetric.streaks,
          veiled: false,
          ranked: true,
          backTooltip: back,
        ),
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (streaks)');
    });

    testWidgets('and the reader the board does not rank is named, not '
        'numbered', (WidgetTester tester) async {
      await _pumpCommunion(
        tester,
        _communionUnrankedBoard,
        locale: const Locale('ar'),
      );
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion (unranked)',
        expectedArabic: _communionRuns(
          ar,
          metric: LeaderboardMetric.light,
          veiled: false,
          ranked: false,
          backTooltip: back,
        ),
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (unranked)');
    });

    testWidgets('and the CHEER toast is a run of its own', (
      WidgetTester tester,
    ) async {
      await _pumpCommunion(tester, _communionBoard, locale: const Locale('ar'));
      final String back = await arabicBackTooltip();

      await tester.tap(find.text(_communionWitness.fullName));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      await expectArabicTypography(
        tester,
        screen: '/communion (cheer toast)',
        expectedArabic: <String>[
          ..._communionRuns(
            ar,
            metric: LeaderboardMetric.light,
            veiled: false,
            ranked: true,
            backTooltip: back,
          ),

          ar.leaderboardCheerSent(_communionWitness.fullName),
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (cheer toast)');
    });

    testWidgets(
      'and the WEEKLY countdown is pinned, which the page cannot do',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          evaPrimitiveHarness(
            theme: EvaThemeDark.theme,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
            child: CommunionCountdownLine(
              window: LeaderboardWindow.weekly,
              now: DateTime(2026, 1, 7, 10, 30),
            ),
          ),
        );
        await tester.pump();

        await expectArabicTypography(
          tester,
          screen: '/communion (weekly countdown)',
          expectedArabic: <String>[
            ar.leaderboardResetsIn(ar.digits(4), ar.digits(13), 'ي', 'س'),
          ],
        );
        await expectNoTofuInAnyRun(
          tester,
          screen: '/communion (weekly countdown)',
        );
      },
    );

    testWidgets('and the FAILED board is the retry label and nothing else', (
      WidgetTester tester,
    ) async {
      await _pumpCommunionFailed(tester, locale: const Locale('ar'));
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion (failed)',
        expectedArabic: <String>[
          ar.leaderboardTitle,
          back,
          ar.leaderboardVeil,
          ar.leaderboardWindowWeekly,
          ar.leaderboardWindowMonthly,
          ar.leaderboardWindowAllTime,
          ar.leaderboardMetricLight,
          ar.leaderboardMetricStreaks,

          ar.readingRetry,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (failed)');
    });

    testWidgets('and the EMPTY board is two more runs', (
      WidgetTester tester,
    ) async {
      await _pumpCommunion(
        tester,
        _communionEmptyBoard,
        locale: const Locale('ar'),
      );
      final String back = await arabicBackTooltip();

      await expectArabicTypography(
        tester,
        screen: '/communion (empty)',
        expectedArabic: <String>[
          ar.leaderboardTitle,
          back,
          ar.leaderboardVeil,
          ar.leaderboardWindowWeekly,
          ar.leaderboardWindowMonthly,
          ar.leaderboardWindowAllTime,
          ar.leaderboardMetricLight,
          ar.leaderboardMetricStreaks,
          ar.leaderboardNoReset,

          ar.leaderboardEmptyTitle,
          ar.leaderboardEmptyBody,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/communion (empty)');
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await _pumpCommunion(tester, _communionBoard);
      await _expectNoArabic(tester, '/communion');

      await expectNoTofuInAnyRun(tester, screen: '/communion (en)');
    });
  });

  group('`/journey` — the reader\'s journey', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, on the ready screen', (
      WidgetTester tester,
    ) async {
      await _pumpJourney(tester, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/journey',
        expectedArabic: _journeyReadyRuns(ar),
      );

      await expectNoTofuInAnyRun(tester, screen: '/journey');
    });

    testWidgets('and the FAILED screen is the app bar and the retry label', (
      WidgetTester tester,
    ) async {
      await _pumpJourney(tester, locale: const Locale('ar'), failed: true);

      await expectArabicTypography(
        tester,
        screen: '/journey (failed)',
        expectedArabic: <String>[
          ar.journeyTitle,
          ar.journeyRowBoard,
          ar.journeyRowSettings,

          ar.journeyRetry,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/journey (failed)');
    });

    testWidgets('and in English renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await _pumpJourney(tester);
      await _expectNoArabic(tester, '/journey');

      await expectNoTofuInAnyRun(tester, screen: '/journey (en)');
    });

    group('the typeface rule, and why the mono face cannot be left alone', () {
      test('and the mono face carries neither an Arabic glyph nor a digit', () {
        expect(
          familyCovers(EvaTypography.monoFamily, <int>[0x0628, 0x0644]),
          isFalse,
          reason:
              'JetBrains Mono carries no Arabic glyph at all, so every Arabic run '
              'this screen paints has to have been swapped out of it',
        );
        expect(
          familyCovers(EvaTypography.monoFamily, <int>[0x0667]),
          isFalse,
          reason:
              'and no Arabic-Indic digit either — which is what makes the '
              'digit-bearing runs (the hero, the three rings, the sky line\'s two '
              'counts and the medals\' count) the sharpest case',
        );
      });

      testWidgets('and every mono run on this screen is on a face that has them', (
        WidgetTester tester,
      ) async {
        await _pumpJourney(tester, locale: const Locale('ar'));

        final List<RenderedRun> runs = await arabicRuns(tester);
        final Map<String, String> families = <String, String>{
          for (final RenderedRun run in runs) run.label: run.family,
        };

        for (final String label in _journeyMonoRuns(ar)) {
          expect(
            families[label],
            EvaTypography.arabicFamily,
            reason:
                '`$label` is one of the screen\'s mono runs, and the mono face '
                'carries neither the Arabic letters nor the Arabic-Indic digits '
                'it needs. The family is what `arabicAware` resolved it to.',
          );
        }

        for (final String label in _journeyDigitRuns(ar)) {
          expect(
            families[label],
            EvaTypography.arabicFamily,
            reason:
                '`$label` carries an Arabic-Indic digit, and no bundled Latin '
                'face carries one. The family is what `arabicAware` resolved it '
                'to.',
          );
        }

        expect(
          <String>{for (final RenderedRun run in runs) run.family},
          <String>{EvaTypography.arabicFamily},
        );
      });
    });

    group('the glyphs, and the four that cannot be typed at all', () {
      test('the four missing marks are in no bundled family', () {
        for (final int codepoint in <int>[0x2726, 0x2720, 0x2629, 0x2699]) {
          for (final String family in kBundledFontFamilies) {
            expect(
              codepointsForFamily(family).contains(codepoint),
              isFalse,
              reason:
                  'U+${codepoint.toRadixString(16).toUpperCase()} is in $family — '
                  'so the painted substitutes this screen ships are not the only '
                  'way it could have been drawn, and the decision needs '
                  're-reading',
            );
          }
        }
      });

      test('the fleuron is in EB Garamond alone', () {
        for (final String family in kBundledFontFamilies) {
          expect(
            codepointsForFamily(family).contains(0x2767),
            family == 'EBGaramond',
            reason:
                'U+2767 is in $family — the fleuron is drawn as text in the '
                'scripture family, and that only holds while EB Garamond is the '
                'one family that carries it',
          );
        }
      });

      test('and the percent sign the Arabic arm uses is in Amiri', () {
        expect(
          familyCovers(EvaTypography.arabicFamily, <int>[0x066A]),
          isTrue,
          reason:
              'U+066A is missing from Amiri, so the Arabic arm\'s percentage '
              'would be a tofu box',
        );
        for (final String family in kBundledFontFamilies) {
          expect(
            codepointsForFamily(family).contains(0x0025),
            isTrue,
            reason:
                'U+0025 is missing from $family — and that is exactly why the '
                'Arabic arm cannot carry the Latin sign: it would render, and '
                'nobody would notice',
          );
        }
      });

      testWidgets('and none of the four is typed anywhere on the screen', (
        WidgetTester tester,
      ) async {
        await _pumpJourney(tester, locale: const Locale('ar'));

        final List<RenderedRun> runs = await renderedRuns(tester);
        for (final RenderedRun run in runs) {
          for (final int codepoint in <int>[0x2726, 0x2720, 0x2629, 0x2699]) {
            expect(
              run.label.runes,
              isNot(contains(codepoint)),
              reason:
                  '`${run.label}` carries U+${codepoint.toRadixString(16).toUpperCase()}, '
                  'which is in no bundled family — it would be a tofu box on '
                  '/journey',
            );
          }
        }

        expect(find.byType(FourPointedStar), findsNWidgets(3));
        expect(find.byIcon(Icons.settings), findsOneWidget);
        expect(find.byIcon(Icons.emoji_events), findsOneWidget);
        expect(find.text('❧'), findsOneWidget);
      });

      testWidgets('and the fleuron is pinned to the scripture face on the '
          'Arabic arm too', (WidgetTester tester) async {
        await _pumpJourney(tester, locale: const Locale('ar'));

        final Text fleuron = tester.widget<Text>(find.text('❧'));
        expect(
          fleuron.style?.fontFamily,
          EvaTypography.scriptureFamily,
          reason:
              'the fleuron is not Arabic content, so it stays on the scripture '
              'face on both arms — the pin is what keeps the Arabic arm from '
              'tofu-ing it',
        );
      });

      testWidgets(
        'and the Arabic arm writes `٪` where the Latin arm writes `%`',
        (WidgetTester tester) async {
          await _pumpJourney(tester, locale: const Locale('ar'));

          final List<RenderedRun> runs = await arabicRuns(tester);
          final List<String> values = <String>[
            for (final RenderedRun run in runs)
              if (run.label.endsWith('٪') || run.label.endsWith('%')) run.label,
          ];

          expect(
            values,
            hasLength(2),
            reason:
                'the two ratio rings carry a sign and the count ring carries none — '
                'the values on screen were $values',
          );
          for (final String value in values) {
            expect(
              value,
              endsWith('٪'),
              reason:
                  'the Arabic arm writes U+066A and not U+0025. Both are in the '
                  'bundled fonts, so the Latin sign would render and nobody would '
                  'notice: `$value` is the defect this row exists to catch',
            );
            expect(value, isNot(contains('%')));
          }

          expect(values.first.codeUnitAt(values.first.length - 1), 0x066A);
        },
      );
    });

    group('the direction, and the two rules the prototype states', () {
      testWidgets('the rows\' chevron mirrors under RTL', (
        WidgetTester tester,
      ) async {
        final List<String> ltr = await _chevronMask(tester, TextDirection.ltr);
        final List<String> rtl = await _chevronMask(tester, TextDirection.rtl);

        expect(
          ltr.length,
          rtl.length,
          reason:
              'the two arms drew the chevron at the same height, so the '
              'comparison below is between two shapes and not two windows',
        );
        expect(
          _pixelDifferences(rtl, ltr.map(_reverseRow).toList()),
          lessThanOrEqualTo(1),
          reason:
              'the RTL chevron is the LTR chevron mirrored — the same shape, '
              'pointing the other way. The one pixel of slack is the '
              'antialiasing of the point, which lands on a different side of '
              'the pixel grid on the two arms.',
        );
        expect(
          rtl,
          isNot(ltr),
          reason: 'and it is therefore not the same glyph as the LTR chevron',
        );
      });

      testWidgets('and the app bar\'s two pills do not mirror', (
        WidgetTester tester,
      ) async {
        await _pumpJourney(tester, locale: const Locale('ar'));

        expect(
          find.byIcon(Icons.arrow_back_ios_new),
          findsNothing,
          reason:
              'the journey is a tab, so it has no back control at all — the '
              'prototype\'s own journey carries a spacer, not a chevron',
        );
        expect(
          _isFlipped(tester, find.byIcon(Icons.emoji_events)),
          isFalse,
          reason:
              'the trophy is the prototype\'s `.iconbtn` (`:151`), and no '
              '`[dir=rtl]` rule mentions `.iconbtn` — a pill does not mirror',
        );
        expect(
          _isFlipped(tester, find.byIcon(Icons.settings)),
          isFalse,
          reason: 'and neither does the gear beside it',
        );
      });

      testWidgets('and the rings and the medals keep the prototype\'s order', (
        WidgetTester tester,
      ) async {
        final JourneyRings rings = deriveJourneyRings(_journeyHistory);
        final AppLocalizations en = AppLocalizationsEn();

        await _pumpJourney(tester);

        expect(
          _leftOf(
            tester,
            journeyPercent(en, rings.completion),
            en.digits(rings.answered),
          ),
          isTrue,
          reason: 'the verses ring is left of the quizzes ring under LTR',
        );
        expect(
          _leftOf(
            tester,
            en.digits(rings.answered),
            journeyPercent(en, rings.accuracy),
          ),
          isTrue,
          reason: 'and the quizzes ring is left of the accuracy ring',
        );

        expect(
          _leftOf(
            tester,
            monoCapsText(Medal.firstLight.label(en), TextDirection.ltr),
            monoCapsText(Medal.psalmist.label(en), TextDirection.ltr),
          ),
          isTrue,
          reason: 'the first medal is leftmost under LTR',
        );
      });

      testWidgets('and they reverse under RTL, exactly as the prototype does', (
        WidgetTester tester,
      ) async {
        final JourneyRings rings = deriveJourneyRings(_journeyHistory);

        await _pumpJourney(tester, locale: const Locale('ar'));

        expect(
          _leftOf(
            tester,
            journeyPercent(ar, rings.accuracy),
            ar.digits(rings.answered),
          ),
          isTrue,
          reason:
              'under RTL the accuracy ring is the leftmost one, because the row '
              'reverses exactly as the prototype\'s flex row does',
        );
        expect(
          _leftOf(
            tester,
            ar.digits(rings.answered),
            journeyPercent(ar, rings.completion),
          ),
          isTrue,
          reason: 'and the verses ring is the rightmost one',
        );

        expect(
          _leftOf(
            tester,
            Medal.streakSeven.label(ar),
            Medal.firstLight.label(ar),
          ),
          isTrue,
          reason:
              'under RTL the third medal is left of the first, which is the '
              'strip reversing the way `.medals` does (`:410`, `display:flex`)',
        );
      });
    });
  });

  group('`/dock` — the five-slot dock', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm draws the five slot labels', (
      WidgetTester tester,
    ) async {
      await _pumpDock(tester, locale: const Locale('ar'));

      await expectArabicTypography(
        tester,
        screen: '/dock',
        expectedArabic: <String>[
          ar.dockHome,
          ar.dockRead,
          ar.dockToday,
          ar.dockBoard,
          ar.dockJourney,
        ],
      );

      await expectNoTofuInAnyRun(tester, screen: '/dock');
    });

    testWidgets('and in English it renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await _pumpDock(tester);
      await _expectNoArabic(tester, '/dock');
      await expectNoTofuInAnyRun(tester, screen: '/dock (en)');
    });
  });

  group('`/servant` — the portal\'s hub', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, with the admin\'s four sections', (
      WidgetTester tester,
    ) async {
      await pumpServant(
        tester,
        ServantHomePage(
          roleAccess: LiveRoleAccess(() => UserRole.adminServant),

          today: () => fixedServantToday,
        ),
        locale: const Locale('ar'),
      );

      await expectArabicTypography(
        tester,
        screen: '/servant',
        expectedArabic: <String>[
          ar.servantHubTitle,

          ar.servantHubRoleAdmin,

          'الأربعاء، ٢١ أكتوبر',
          ar.servantHubReportTitle,

          ar.servantHubReportBlurb,
          ar.servantHubDutiesLabel,
          ar.servantHubScheduleTitle,
          ar.servantHubScheduleBlurb,
          ar.servantHubQuestionsTitle,
          ar.servantHubQuestionsBlurb,
          ar.servantHubReaderTitle,
          ar.servantHubReaderBlurb,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/servant');
    });

    testWidgets('and in English it renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      await pumpServant(
        tester,
        ServantHomePage(
          roleAccess: LiveRoleAccess(() => UserRole.adminServant),
          today: () => fixedServantToday,
        ),
      );
      await _expectNoArabic(tester, '/servant');
    });
  });

  group('`/servant/report` — the cohort\'s daily roster', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, on the empty form', (
      WidgetTester tester,
    ) async {
      final ServantReportCubit cubit = stubServantReportCubit();
      addTearDown(cubit.close);

      await pumpServant(
        tester,
        ServantReportPage(cubit: cubit),
        locale: const Locale('ar'),
      );

      await expectArabicTypography(
        tester,
        screen: '/servant/report',
        expectedArabic: <String>[
          ar.servantReportTitle,

          ar.servantCohortAndDayLabel,
          ar.servantReportGroupLabel,
          ar.servantReportDateLabel,
          ar.servantReportSubmit,

          'رجوع',
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/servant/report');
    });

    testWidgets('and in English it renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      final ServantReportCubit cubit = stubServantReportCubit();
      addTearDown(cubit.close);

      await pumpServant(tester, ServantReportPage(cubit: cubit));
      await _expectNoArabic(tester, '/servant/report');
    });
  });

  group('`/servant/schedule` — scheduling a reading', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, on the empty form', (
      WidgetTester tester,
    ) async {
      final ScheduleReadingCubit cubit = stubScheduleReadingCubit();
      addTearDown(cubit.close);

      await pumpServant(
        tester,
        ScheduleReadingPage(cubit: cubit),
        locale: const Locale('ar'),
      );

      await expectArabicTypography(
        tester,
        screen: '/servant/schedule',
        expectedArabic: <String>[
          ar.servantScheduleTitle,

          ar.servantCohortAndDayLabel,
          ar.servantPassageLabel,
          ar.servantQuestionLabel,

          'رجوع',
          ar.servantScheduleGroupIdsLabel,
          ar.servantScheduleGroupIdsHint,
          ar.servantScheduleDateLabel,
          ar.servantScheduleDateHint,
          ar.servantScheduleBookLabel,
          ar.servantScheduleStartChapterLabel,
          ar.servantScheduleStartVerseLabel,
          ar.servantScheduleEndChapterLabel,
          ar.servantScheduleEndVerseLabel,
          ar.servantScheduleExcludedLabel,
          ar.servantScheduleExcludedHint,
          ar.servantScheduleAiLabel,
          ar.servantScheduleAiWarning,
          ar.servantScheduleUpsertWarning,
          ar.servantScheduleSubmit,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/servant/schedule');
    });

    testWidgets('and in English it renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      final ScheduleReadingCubit cubit = stubScheduleReadingCubit();
      addTearDown(cubit.close);

      await pumpServant(tester, ScheduleReadingPage(cubit: cubit));
      await _expectNoArabic(tester, '/servant/schedule');
    });
  });

  group('`/servant/questions` — the question editor', () {
    final AppLocalizations ar = AppLocalizationsAr();

    testWidgets('the Arabic arm, on the empty editor', (
      WidgetTester tester,
    ) async {
      final QuestionAuthoringCubit cubit = stubQuestionAuthoringCubit();
      addTearDown(cubit.close);

      await pumpServant(
        tester,
        QuestionAuthoringPage(cubit: cubit),
        locale: const Locale('ar'),
      );

      await expectArabicTypography(
        tester,
        screen: '/servant/questions',
        expectedArabic: <String>[
          ar.servantQuestionsTitle,

          ar.servantTheReadingLabel,
          ar.servantQuestionLabel,
          ar.servantAnswerLabel,

          'رجوع',
          ar.servantQuestionsReadingIdLabel,
          ar.servantQuestionsReadingIdNote,
          ar.servantQuestionsTypeMcq,
          ar.servantQuestionsTypeTrueFalse,
          ar.servantQuestionsTypeShortAnswer,
          ar.servantQuestionsPromptArLabel,
          ar.servantQuestionsPromptEnLabel,
          ar.servantQuestionsAddOption,

          ar.servantQuestionsCorrectAnswerLabel,
          ar.servantQuestionsPointsLabel,
          ar.servantQuestionsOrderLabel,
          ar.servantQuestionsDraftButton,
          ar.servantQuestionsCommitButton,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/servant/questions');
    });

    testWidgets('the Arabic arm, on a short-answer question', (
      WidgetTester tester,
    ) async {
      final QuestionAuthoringCubit cubit = stubQuestionAuthoringCubit();
      addTearDown(cubit.close);
      cubit.setType(QuestionType.shortAnswer);

      await pumpServant(
        tester,
        QuestionAuthoringPage(cubit: cubit),
        locale: const Locale('ar'),
      );

      await expectArabicTypography(
        tester,
        screen: '/servant/questions',
        expectedArabic: <String>[
          ar.servantQuestionsTitle,

          ar.servantTheReadingLabel,
          ar.servantQuestionLabel,
          ar.servantAnswerLabel,
          'رجوع',
          ar.servantQuestionsReadingIdLabel,
          ar.servantQuestionsReadingIdNote,
          ar.servantQuestionsTypeMcq,
          ar.servantQuestionsTypeTrueFalse,
          ar.servantQuestionsTypeShortAnswer,
          ar.servantQuestionsPromptArLabel,
          ar.servantQuestionsPromptEnLabel,

          ar.servantQuestionsEmptyOptions,
          ar.servantQuestionsCorrectAnswerLabel,
          ar.servantQuestionsPointsLabel,
          ar.servantQuestionsOrderLabel,
          ar.servantQuestionsDraftButton,
          ar.servantQuestionsCommitButton,
        ],
      );
      await expectNoTofuInAnyRun(tester, screen: '/servant/questions');
    });

    testWidgets('and in English it renders no Arabic at all', (
      WidgetTester tester,
    ) async {
      final QuestionAuthoringCubit cubit = stubQuestionAuthoringCubit();
      addTearDown(cubit.close);

      await pumpServant(tester, QuestionAuthoringPage(cubit: cubit));
      await _expectNoArabic(tester, '/servant/questions');
    });
  });

  group('the ARM ITSELF, and what the two hard-coded states of the rule do', () {
    // The three properties the whole mechanism rests on, tested as a plain function
    // with no widget tree — so they are a unit test rather than a widget test, and a
    // reader can check them in three lines.
    test('and which bundled families can render Arabic is now a decision', () {
      // THIS WAS A SINGLETON AND IS NOT ANY MORE. It read "Amiri is the only
      // bundled family that can render Arabic", which was true when the redesign
      // had not landed and `eva/redesign.html` names TWO Arabic faces:
      //
      //   --ar     Amiri                  arabic SCRIPTURE
      //   --ui-ar  IBM Plex Sans Arabic   arabic chrome
      //
      // Both are bundled, so "the only family" has no referent. What replaced it
      // is the pair that matters, asserted in both directions because a resolver
      // that returned either one for both would leave two roles rendering
      // identically and no notice taken.
      expect(
        familyCovers(EvaTypography.arabicFamily, <int>[0x0628, 0x0644]),
        isTrue,
        reason: 'Amiri must render Arabic — it is the scripture face',
      );
      expect(
        familyCovers(EvaTypography.uiArabicFamily, <int>[0x0628, 0x0644]),
        isTrue,
        reason:
            'IBM Plex Sans Arabic must render Arabic — it is the chrome face, '
            'and every Arabic label in the app now routes through it',
      );
      expect(
        EvaTypography.uiArabicFamily,
        isNot(EvaTypography.arabicFamily),
        reason: 'the split is the whole point; sharing one family undoes it',
      );
      // The Latin faces still must not render Arabic. This is what makes the
      // assertion above a discrimination rather than a tautology — if every family
      // "covered" Arabic, checking that two of them do would mean nothing.
      for (final String family in <String>[
        EvaTypography.uiFamily,
        EvaTypography.monoFamily,
        EvaTypography.displayFamily,
        EvaTypography.scriptureFamily,
      ]) {
        expect(
          familyCovers(family, <int>[0x0628, 0x0644]),
          isFalse,
          reason:
              '$family is a Latin face. If it now reports Arabic coverage the '
              'whole gate has stopped discriminating.',
        );
      }
    });

    test(
      'and it carries ASCII too, which is what makes a `Failure.message` safe',
      () {
        expect(
          familyCovers(EvaTypography.arabicFamily, <int>[
            0x20,
            0x30,
            0x39,
            0x41,
            0x5A,
            0x61,
            0x7A,
            0x2014,
            0x3A,
            0x2F,
          ]),
          isTrue,
          reason:
              '`ErrorView` and `streak_flame_row` both render a `Failure.message`, '
              'which is the **server\'s** text verbatim — English today, and '
              'whatever the server writes tomorrow. Swapping to Amiri under RTL is '
              'only safe if Amiri renders the Latin too.',
        );
      },
    );

    test(
      '`arabicAware` is exactly identity under LTR and a family swap under RTL',
      () {
        const TextStyle base = TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Color(0xFFEAE8F5),
          letterSpacing: 0.4,
        );
        final TextStyle ltr = arabicAware(base, TextDirection.ltr);
        expect(
          ltr.fontFamily,
          isNull,
          reason: 'the Latin arm keeps its inherited family',
        );
        expect(ltr.fontSize, base.fontSize);
        expect(ltr.fontWeight, base.fontWeight);
        expect(ltr.color, base.color);
        expect(ltr.letterSpacing, base.letterSpacing);

        final TextStyle rtl = arabicAware(base, TextDirection.rtl);
        expect(rtl.fontFamily, EvaTypography.arabicFamily);

        expect(rtl.fontSize, base.fontSize);
        expect(rtl.fontWeight, base.fontWeight);
        expect(rtl.color, base.color);
        expect(rtl.letterSpacing, base.letterSpacing);
      },
    );

    test(
      '`arabicAwareFamily` agrees with it, and never returns an empty name',
      () {
        expect(
          arabicAwareFamily(TextDirection.rtl, EvaTypography.uiFamily),
          EvaTypography.arabicFamily,
        );
        expect(
          arabicAwareFamily(TextDirection.ltr, EvaTypography.uiFamily),
          EvaTypography.uiFamily,
        );
        expect(
          arabicAwareFamily(TextDirection.rtl, EvaTypography.monoFamily),
          EvaTypography.arabicFamily,
          reason:
              'the Latin face is the *starting point*, not the answer — a caller that '
              'passed Space Mono must still get Amiri on the Arabic arm.',
        );
      },
    );

    test('the Arabic predicate is a BLOCK range, and `رجوع` proves it', () {
      final String back = AppLocalizationsAr().readingBack;
      expect(
        back,
        'رجوع',
        reason:
            'the ARB is the declaration now — if the translator changes this, this '
            'probe is measuring a different string and the codepoints below may not '
            'be absent from it any more, which is the point of the assertions',
      );
      expect(containsArabic(back), isTrue);
      expect(back.runes, isNot(contains(0x0628)));
      expect(back.runes, isNot(contains(0x0644)));
      expect(back.runes, isNot(contains(0x064E)));
      expect(back.runes, isNot(contains(0x0665)));

      expect(isArabicRune(0x0600), isTrue);
      expect(isArabicRune(0x0750), isTrue);
      expect(isArabicRune(0xFB50), isTrue);
      expect(isArabicRune(0xFE70), isTrue);
      expect(isArabicRune(0x06FF), isTrue);
      expect(isArabicRune(0x077F), isTrue);
      expect(isArabicRune(0xFDFF), isTrue);
      expect(isArabicRune(0xFEFF), isTrue);

      expect(isArabicRune(0x05FF), isFalse);
      expect(isArabicRune(0x0700), isFalse);
      expect(isArabicRune(0x074F), isFalse);
      expect(isArabicRune(0x0780), isFalse);
      expect(isArabicRune(0xFB4F), isFalse);
      expect(isArabicRune(0xFE00), isFalse);
      expect(isArabicRune(0xFE70 - 1), isFalse);

      expect(containsArabic('John 3:1-5'), isFalse);
      expect(containsArabic('Continue'), isFalse);
      expect(containsArabic('٤'), isTrue, reason: 'Arabic-Indic digit four');
      expect(containsArabic('٤'), isTrue);
    });
  });
}

AuthBloc _authBloc() {
  final FakeAuthRepository repo = FakeAuthRepository(AuthLocalDataSource());
  final AuthBloc bloc = AuthBloc(
    signIn: SignIn(repo),
    getCurrentSession: GetCurrentSession(repo),
    signOut: SignOut(repo),
  );
  addTearDown(bloc.close);
  return bloc;
}

const LeaderboardBoard _communionBoard = LeaderboardBoard(
  window: LeaderboardWindow.allTime,
  groupId: 3,
  rows: <LeaderboardRow>[
    LeaderboardRow(
      userId: 'u1',
      fullName: 'Peter George',
      currentStreak: 12,
      rank: 1,
      score: 1280,
      initials: 'PG',
    ),
    LeaderboardRow(
      userId: 'u2',
      fullName: 'Ana Silva',
      currentStreak: 8,
      rank: 2,
      score: 940,
      initials: 'AS',
    ),
    LeaderboardRow(
      userId: 'u3',
      fullName: 'Mariam Anton',
      currentStreak: 5,
      rank: 3,
      score: 610,
      initials: 'MA',
    ),
    LeaderboardRow(
      userId: 'u4',
      fullName: 'David Mina',
      currentStreak: 2,
      rank: 4,
      score: 560,
      initials: 'DM',
    ),
    LeaderboardRow(
      userId: 'u5',
      fullName: 'Noor Haddad',
      currentStreak: 1,
      rank: 5,
      score: 300,
      initials: 'NH',
    ),
  ],
  standing: _communionStanding,
  cohortSize: 5,
);

const LeaderboardBoard _communionEmptyBoard = LeaderboardBoard(
  window: LeaderboardWindow.allTime,
  groupId: 3,
  rows: <LeaderboardRow>[],
  standing: null,
  cohortSize: 0,
);

const LeaderboardBoard _communionUnrankedBoard = LeaderboardBoard(
  window: LeaderboardWindow.allTime,
  groupId: 3,
  rows: <LeaderboardRow>[
    LeaderboardRow(
      userId: 'u1',
      fullName: 'Peter George',
      currentStreak: 12,
      rank: 1,
      score: 1280,
      initials: 'PG',
    ),
    LeaderboardRow(
      userId: 'u2',
      fullName: 'Ana Silva',
      currentStreak: 8,
      rank: 2,
      score: 940,
      initials: 'AS',
    ),
    LeaderboardRow(
      userId: 'u3',
      fullName: 'Mariam Anton',
      currentStreak: 5,
      rank: 3,
      score: 610,
      initials: 'MA',
    ),
    LeaderboardRow(
      userId: 'u4',
      fullName: 'David Mina',
      currentStreak: 2,
      rank: 4,
      score: 560,
      initials: 'DM',
    ),
    LeaderboardRow(
      userId: 'u5',
      fullName: 'Noor Haddad',
      currentStreak: 1,
      rank: 5,
      score: 300,
      initials: 'NH',
    ),
  ],
  standing: LeaderboardStanding(rank: null, score: 0),
  cohortSize: 5,
);

final LeaderboardRow _communionWitness = _communionBoard.rows[4];

const String _communionSessionName = 'David Mina';

List<String> _communionRuns(
  AppLocalizations ar, {
  required LeaderboardMetric metric,
  required bool veiled,
  required bool ranked,
  required String backTooltip,
}) {
  final List<LeaderboardRow> ordered = leaderboardOrder(
    _communionBoard.rows,
    metric,
  );
  final List<String> declared = <String>[
    ar.leaderboardTitle,

    backTooltip,

    ar.leaderboardVeil,

    ar.leaderboardWindowWeekly,
    ar.leaderboardWindowMonthly,
    ar.leaderboardWindowAllTime,

    ar.leaderboardMetricLight,
    ar.leaderboardMetricStreaks,

    ar.leaderboardNoReset,

    for (final LeaderboardRow row in ordered.take(3))
      ar.digits(leaderboardValueOf(row, metric)),

    for (int place = 1; place <= 3; place++) ar.digits(place),
  ];

  for (int index = 0; index < ordered.length; index++) {
    final LeaderboardRow row = ordered[index];

    final int position = leaderboardPositionOf(ordered, row);
    final bool isReader = ranked && row.rank == _communionStanding.rank;

    final String? name = _communionName(
      ar,
      row,
      position,
      isReader: isReader,
      veiled: veiled,
    );
    if (name != null) declared.add(name);

    if (index >= 3) {
      declared.addAll(<String>[
        ar.digits(position),
        _communionSubline(ar, row, metric),
        ar.digits(leaderboardValueOf(row, metric)),
      ]);
    }
  }

  if (!ranked) {
    declared.add('$_communionSessionName · ${ar.leaderboardYou}');
    declared.add(ar.leaderboardUnranked);
    return declared;
  }

  final LeaderboardRow reader = leaderboardReaderRow(
    _communionBoard.rows,
    standingRank: _communionStanding.rank,
  )!;
  final int position = leaderboardPositionOf(ordered, reader);
  declared.add('${reader.fullName} · ${ar.leaderboardYou}');
  declared.add(ar.digits(position));
  declared.add(ar.digits(leaderboardValueOf(reader, metric)));

  final LeaderboardGap? gap = leaderboardGapFor(
    ordered: ordered,
    readerPosition: position,
    metric: metric,
  );
  if (gap != null) {
    final String above = veiled
        ? ar.leaderboardWitness(ar.digits(gap.abovePosition))
        : gap.aboveName;
    final String base = ar.leaderboardGapLine(above, ar.digits(gap.gap));

    declared.add(
      gap.verses == null
          ? base
          : '$base · ${ar.leaderboardPassHint(ar.digits(gap.verses!))}',
    );
  }

  return declared;
}

String? _communionName(
  AppLocalizations ar,
  LeaderboardRow row,
  int position, {
  required bool isReader,
  required bool veiled,
}) {
  if (veiled && !isReader) return ar.leaderboardWitness(ar.digits(position));
  if (isReader) return '${row.fullName} · ${ar.leaderboardYou}';
  return null;
}

String _communionSubline(
  AppLocalizations ar,
  LeaderboardRow row,
  LeaderboardMetric metric,
) => switch (metric) {
  LeaderboardMetric.light =>
    '${ar.digits(row.currentStreak)} ${ar.leaderboardMetricStreaks}',
  LeaderboardMetric.streaks =>
    '${ar.digits(row.score)} ${ar.leaderboardMetricLight}',
};

Future<String> arabicBackTooltip() async =>
    (await GlobalMaterialLocalizations.delegate.load(const Locale('ar')))
        .backButtonTooltip;

const LeaderboardStanding _communionStanding = LeaderboardStanding(
  rank: 4,
  score: 560,
);

final class _CommunionAuthRepo implements AuthRepository {
  const _CommunionAuthRepo();

  @override
  Future<Result<AuthSession>> getCurrentSession() async =>
      Result<AuthSession>.of(
        AuthSession(
          userId: 'u4',
          displayName: _communionSessionName,
          email: 'david@example.com',
          initials: 'DM',
          createdAt: DateTime.utc(2026),
        ),
      );

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) async => getCurrentSession();

  @override
  Future<Result<void>> signOut() async => Result<void>.of(null);
}

final class _CommunionFailingRepo implements LeaderboardRepository {
  const _CommunionFailingRepo();

  @override
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  }) async => const Left<Failure, LeaderboardBoard>(
    Failure(
      kind: FailureKind.validation,
      message: 'Could not read the leaderboard: x-group-id is not a number',
    ),
  );
}

final class _CommunionRepo implements LeaderboardRepository {
  const _CommunionRepo(this.answer);

  final LeaderboardBoard answer;

  @override
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  }) async => Result<LeaderboardBoard>.of(answer);
}

Future<void> _pumpCommunionFailed(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  settingsHarness(initial: const UserSettings());
  final LeaderboardCubit cubit = LeaderboardCubit(
    loadLeaderboard: const LoadLeaderboard(_CommunionFailingRepo()),
    getReaderSession: const GetBoardReaderSession(_CommunionAuthRepo()),
    cheerRepository: LocalCheerRepository(CheerLocalDataSource()),
  );
  addTearDown(cubit.close);

  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      locale: locale,
      textDirection: locale.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: settingsScope(tester, CommunionPage(cubit: cubit)),
    ),
  );
  for (int frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _pumpCommunion(
  WidgetTester tester,
  LeaderboardBoard board, {
  Locale locale = const Locale('en'),
  bool veiled = false,
  LeaderboardMetric metric = LeaderboardMetric.light,
}) async {
  settingsHarness(initial: UserSettings(veilWitnesses: veiled));
  final LeaderboardCubit cubit = LeaderboardCubit(
    loadLeaderboard: LoadLeaderboard(_CommunionRepo(board)),
    getReaderSession: const GetBoardReaderSession(_CommunionAuthRepo()),
    cheerRepository: LocalCheerRepository(CheerLocalDataSource()),
  );
  addTearDown(cubit.close);

  cubit.selectMetric(metric);

  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      locale: locale,

      textDirection: locale.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: settingsScope(tester, CommunionPage(cubit: cubit)),
    ),
  );
  for (int frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _expectNoArabic(WidgetTester tester, String screen) async {
  final List<RenderedRun> arabic = await arabicRuns(tester);
  expect(
    arabic,
    isEmpty,
    reason:
        '$screen was pumped at `en` and rendered Arabic: '
        '${arabic.map((RenderedRun r) => "`${r.label}`").join(", ")}. Either the '
        'strings are not localised for this arm or the locale did not reach the '
        'page.',
  );
}

const Size _settingsWholeScreenSurface = Size(390, 3200);

void _expectTheWholeScreenIsOnTheSurface(
  WidgetTester tester, {
  required String restoreRowTitle,
}) {
  final Finder restoreRow = find.text(restoreRowTitle);
  expect(
    restoreRow,
    findsOneWidget,
    reason:
        'the restore row is on the screen — it is the last row of the sixth '
        'group, and the scroll view below is measured through it.',
  );
  final ScrollableState page = tester.state<ScrollableState>(
    find.ancestor(of: restoreRow, matching: find.byType(Scrollable)).first,
  );
  expect(
    page.position.maxScrollExtent,
    0,
    reason:
        'the `/settings` gate is pumped on a surface tall enough to hold the '
        'whole screen, so that every tooltip on it is reachable. The page has '
        'grown past that surface: raise `_settingsWholeScreenSurface`, or the '
        'type-size stepper falls below the fold and its two names stop being '
        'runs.',
  );
}

Future<void> _expectSettingsTofuFree(
  WidgetTester tester, {
  required String screen,
}) async {
  for (final RenderedRun run in await renderedRuns(tester)) {
    if (kFrameworkFamilies.contains(run.family)) continue;
    expect(
      kBundledFontFamilies.contains(run.family),
      isTrue,
      reason:
          '`${run.label}` renders in `${run.family}`, which `pubspec.yaml` does '
          'not declare. A name outside the declared families resolves to the '
          'engine\'s default font with no error at all — and the engine\'s '
          'default font is not one this project ships.',
    );
    if (!kBundledFontFamilies.contains(run.family)) continue;
    final Set<int> available = <int>{
      ...codepointsForFamily(run.family),
      if (run.label.contains(kRestoreGlyph))
        ...codepointsForFamily(EvaTypography.uiFamily),
    };
    final List<int> missing = <int>{
      for (final int unit in run.label.codeUnits)
        if (!isIgnorableCodeUnit(unit) && !available.contains(unit)) unit,
    }.toList()..sort();
    expect(
      missing,
      isEmpty,
      reason:
          '`${run.label}` is rendered in `${run.family}`, which has no glyph for '
          '${missing.map((int u) => 'U+${u.toRadixString(16).toUpperCase()}').join(", ")} — '
          'these would be tofu boxes on $screen.',
    );
  }
}

const List<StreakHistoryEntry> _journeyHistory = <StreakHistoryEntry>[
  StreakHistoryEntry(
    readingId: 'r1',
    scheduledDate: '2026-01-04',
    bookNumber: 43,
    bookNameEn: 'John',
    bookNameAr: 'يوحنا',
    referenceEn: 'John 3:1-5',
    referenceAr: 'يوحنا ٣: ١-٥',
    totalQuestions: 10,
    answeredQuestions: 10,
    correctAnswers: 8,
    pointsEarned: 8,
    isCompleted: true,
  ),
  StreakHistoryEntry(
    readingId: 'r2',
    scheduledDate: '2026-01-03',
    bookNumber: 43,
    bookNameEn: 'John',
    bookNameAr: 'يوحنا',
    referenceEn: 'John 3:6-10',
    referenceAr: 'يوحنا ٣: ٦-١٠',
    totalQuestions: 10,
    answeredQuestions: 10,
    correctAnswers: 8,
    pointsEarned: 8,
    isCompleted: true,
  ),
  StreakHistoryEntry(
    readingId: 'r3',
    scheduledDate: '2026-01-02',
    bookNumber: 19,
    bookNameEn: 'Psalms',
    bookNameAr: 'المزامير',
    referenceEn: 'Psalms 23:1-6',
    referenceAr: 'المزمور ٢٣: ١-٦',
    totalQuestions: 8,
    answeredQuestions: 0,
    correctAnswers: 0,
    pointsEarned: 0,
    isCompleted: false,
  ),
  StreakHistoryEntry(
    readingId: 'r4',
    scheduledDate: '2026-01-01',
    bookNumber: 19,
    bookNameEn: 'Psalms',
    bookNameAr: 'المزامير',
    referenceEn: 'Psalms 23:7-12',
    referenceAr: 'المزمور ٢٣: ٧-١٢',
    totalQuestions: 6,
    answeredQuestions: 6,
    correctAnswers: 4,
    pointsEarned: 4,
    isCompleted: true,
  ),
];

const StreakSummary _journeySummary = StreakSummary(
  currentStreak: 12,
  longestStreak: 6,
  lastCompletedDate: '2026-01-04',
  todayStatus: StreakTodayStatus.completed,
  todayCompleted: true,
  todayScheduled: true,
  nextMilestone: 3,
  daysToMilestone: 3,
);

const List<Medal> _journeyEarnedMedals = Medal.values;

const int _journeyTotalMedals = 12;

const Failure _journeyFailure = Failure(
  kind: FailureKind.network,
  message: 'Could not read the streak: the request timed out',
);

List<String> _journeyReadyRuns(AppLocalizations ar) {
  final JourneyRings rings = deriveJourneyRings(_journeyHistory);

  return <String>[
    ar.journeyTitle,
    ar.journeyRowBoard,
    ar.journeyRowSettings,

    ar.journeyScribe,
    ar.digits(_journeySummary.currentStreak),
    ar.journeyStreakSub,

    journeyPercent(ar, rings.completion),
    ar.journeyRingVerses,
    ar.digits(rings.answered),
    ar.journeyRingQuizzes,
    journeyPercent(ar, rings.accuracy),
    ar.journeyRingAccuracy,

    ar.journeyMedals,
    '${ar.digits(_journeyEarnedMedals.length)} / ${ar.digits(_journeyTotalMedals)}',
    for (final Medal medal in _journeyEarnedMedals) medal.label(ar),

    ar.journeyAccount,
    ar.journeyRowShare,
    ar.journeyRowPlans,
  ];
}

List<String> _journeyMonoRuns(AppLocalizations ar) {
  final JourneyRings rings = deriveJourneyRings(_journeyHistory);

  return <String>[
    ar.journeyScribe,
    ar.journeyStreakSub,

    journeyPercent(ar, rings.completion),
    ar.journeyRingVerses,
    ar.digits(rings.answered),
    ar.journeyRingQuizzes,
    journeyPercent(ar, rings.accuracy),
    ar.journeyRingAccuracy,

    '${ar.digits(_journeyEarnedMedals.length)} / ${ar.digits(_journeyTotalMedals)}',
    for (final Medal medal in _journeyEarnedMedals) medal.label(ar),

    ar.journeyMedals,
    ar.journeyAccount,
  ];
}

List<String> _journeyDigitRuns(AppLocalizations ar) {
  final JourneyRings rings = deriveJourneyRings(_journeyHistory);

  return <String>[
    ar.digits(_journeySummary.currentStreak),

    journeyPercent(ar, rings.completion),
    ar.digits(rings.answered),
    journeyPercent(ar, rings.accuracy),

    '${ar.digits(_journeyEarnedMedals.length)} / ${ar.digits(_journeyTotalMedals)}',

    ar.journeyScribe,
    ar.journeyMedalStreakSeven,
  ];
}

Future<void> _pumpJourney(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool failed = false,
}) async {
  tester.view.physicalSize = const Size(800, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final JourneyCubit cubit = JourneyCubit(
    getReaderSession: const GetJourneyReaderSession(_JourneyAuthRepo()),
    loadStreakSummary: LoadJourneyStreakSummary(
      _JourneyStreakRepo(fails: failed),
    ),
    loadStreakHistory: LoadJourneyStreakHistory(
      _JourneyStreakRepo(fails: failed),
    ),

    medalRepository: MedalRepositoryImpl(MedalLocalDataSource()),
  );
  addTearDown(cubit.close);

  final _JourneyRouter router = _JourneyRouter();
  addTearDown(router.dispose);

  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      locale: locale,

      textDirection: locale.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],

      child: StackRouterScope(
        controller: router,
        stateHash: 0,
        child: JourneyPage(cubit: cubit),
      ),
    ),
  );
  for (int frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _pumpDock(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(800, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      locale: locale,

      textDirection: locale.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: Builder(
        builder: (BuildContext context) => LumenDock(
          items: <LumenDockItem>[
            LumenDockItem(
              label: context.l10n.dockHome,
              glyph: const Icon(Icons.home_outlined, size: 20),
            ),
            LumenDockItem(
              label: context.l10n.dockRead,
              glyph: const Icon(Icons.auto_stories_outlined, size: 20),
            ),
            LumenDockItem(
              label: context.l10n.dockBoard,
              glyph: const Icon(Icons.emoji_events_outlined, size: 20),
            ),
            LumenDockItem(
              label: context.l10n.dockJourney,
              glyph: const Icon(Icons.person_outline, size: 20),
            ),
          ],
          activeIndex: 0,
          onSelect: (int _) {},
        ),
      ),
    ),
  );
  for (int frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

final class _JourneyRouter extends AppRouter {
  _JourneyRouter()
    : super(
        const _JourneyAuthStatus(),
        _JourneyAuthChanges(),

        LiveRoleAccess(() => UserRole.kid),
      );

  @override
  Future<T?> pushPath<T extends Object?>(
    String path, {
    bool includePrefixMatches = false,
    OnNavigationFailure? onFailure,
  }) async => null;

  @override
  Future<bool> maybePop<T extends Object?>([T? result]) async => false;
}

final class _JourneyAuthStatus implements AuthStatus {
  const _JourneyAuthStatus();

  @override
  bool get isAuthenticated => true;
}

final class _JourneyAuthChanges extends ReevaluateListenable {}

final class _JourneyAuthRepo implements AuthRepository {
  const _JourneyAuthRepo();

  @override
  Future<Result<AuthSession>> getCurrentSession() async =>
      Result<AuthSession>.of(
        AuthSession(
          userId: 'u4',
          displayName: 'David Mina',
          email: 'david@example.com',
          initials: 'DM',
          createdAt: DateTime.utc(2026),
        ),
      );

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) => getCurrentSession();

  @override
  Future<Result<void>> signOut() async => Result<void>.of(null);
}

final class _JourneyStreakRepo implements StreakRepository {
  const _JourneyStreakRepo({required this.fails});

  final bool fails;

  @override
  Future<Result<StreakSummary>> summary() async => fails
      ? const Left<Failure, StreakSummary>(_journeyFailure)
      : Result<StreakSummary>.of(_journeySummary);

  @override
  Future<Result<List<StreakHistoryEntry>>> history() async => fails
      ? const Left<Failure, List<StreakHistoryEntry>>(_journeyFailure)
      : Result<List<StreakHistoryEntry>>.of(_journeyHistory);
}

bool _isFlipped(WidgetTester tester, Finder finder) {
  final Finder flips = find.descendant(
    of: finder,
    matching: find.byType(Transform),
  );
  for (final Element element in flips.evaluate()) {
    final Transform flip = element.widget as Transform;
    if (flip.transform.entry(0, 0) < 0) return true;
  }
  return false;
}

bool _leftOf(WidgetTester tester, String left, String right) =>
    tester.getRect(find.text(left)).left <
    tester.getRect(find.text(right)).left;

Future<List<String>> _chevronMask(
  WidgetTester tester,
  TextDirection direction, {
  int threshold = _chevronInkThreshold,
}) async {
  _pinSurface(tester);
  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,

      textDirection: direction,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: const RepaintBoundary(
        key: _journeyChevronKey,
        child: JourneyAccountRows(
          onOpenBoard: _noopJourney,
          onOpenSettings: _noopJourney,
        ),
      ),
    ),
  );
  await tester.pump();

  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(find.byKey(_journeyChevronKey));
  final (Uint8List, int)? captured = await tester.runAsync<(Uint8List, int)>(
    () async {
      final ui.Image image = boundary.toImageSync();
      final ByteData? data = await image.toByteData();
      final int width = image.width;
      image.dispose();
      if (data == null) throw StateError('the chevron produced no pixels');
      return (data.buffer.asUint8List(), width);
    },
  );
  if (captured == null) throw StateError('runAsync returned no pixels');
  final (Uint8List bytes, int stride) = captured;

  final Rect chevron = tester.getRect(find.text('›').first);
  final Rect box = tester.getRect(find.byKey(_journeyChevronKey));
  final int left = (chevron.left - box.left).round();
  final int top = (chevron.top - box.top).round();
  final int width = chevron.width.round();
  final int height = chevron.height.round();

  final List<String> mask = <String>[];
  for (int y = 0; y < height; y++) {
    final StringBuffer row = StringBuffer();
    for (int x = 0; x < width; x++) {
      final int offset = (((top + y) * stride) + (left + x)) * 4;
      row.write(bytes[offset + 3] > threshold ? '1' : '0');
    }
    mask.add(row.toString());
  }
  return _cropToInk(mask);
}

void _pinSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const int _chevronInkThreshold = 64;

List<String> _cropToInk(List<String> mask) {
  int top = mask.length;
  int bottom = -1;
  int left = 1 << 30;
  int right = -1;
  for (int y = 0; y < mask.length; y++) {
    final String row = mask[y];
    for (int x = 0; x < row.length; x++) {
      if (row[x] != '1') continue;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
      if (x < left) left = x;
      if (x > right) right = x;
    }
  }
  if (bottom < 0) return mask;
  return <String>[
    for (int y = top; y <= bottom; y++) mask[y].substring(left, right + 1),
  ];
}

String _reverseRow(String row) => row.split('').reversed.join();

int _pixelDifferences(List<String> a, List<String> b) {
  final int rows = a.length < b.length ? a.length : b.length;
  int differing = 0;
  for (int y = 0; y < rows; y++) {
    final String left = a[y];
    final String right = b[y];
    final int width = left.length < right.length ? left.length : right.length;
    for (int x = 0; x < width; x++) {
      if (left[x] != right[x]) differing++;
    }
    differing += (left.length - width) + (right.length - width);
  }
  differing += (a.length - rows) + (b.length - rows);
  return differing;
}

void _noopJourney() {}

const Key _journeyChevronKey = ValueKey<String>('journey-chevron-boundary');
