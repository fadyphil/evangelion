import 'dart:async';

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/features/quiz/domain/usecases/refresh_session_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/start_session.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/quiz_harness.dart';
import '../../../../support/reading_harness.dart';

/// `/quiz`'s pull-to-refresh **wiring** — the gesture, the `QuizRefreshed`
/// event and the cache-bypassing port call it makes.
///
/// `EvaPullToRefresh`'s behaviour is pinned in
/// `eva_pull_to_refresh_gesture_test.dart` and the event's state contract in
/// `quiz_bloc_test.dart`. What neither can see is the page's half: that a drag
/// on *this* scroll view adds the event at all, and that the future the
/// indicator waits on **completes** — `Bloc.add` is fire-and-forget, so a page
/// that returned it directly would stop the indicator on the next frame and
/// leave the reader looking at the old question.
void main() {
  /// Two moves rather than one `tester.drag`, for the gesture test's reason:
  /// a single move both wins the arena and carries the distance, and
  /// `DragStartBehavior.start` then treats the winning event as the origin.
  Future<TestGesture> pull(WidgetTester tester, double dy) async {
    final TestGesture gesture = await tester.startGesture(
      tester.getCenter(find.byType(CustomScrollView)),
    );
    await gesture.moveBy(const Offset(0, kDragSlopDefault));
    await tester.pump();
    await gesture.moveBy(Offset(0, dy));
    await tester.pump();
    return gesture;
  }

  /// Lets the refresh round trip and the indicator's settle land.
  Future<void> letRefreshLand(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  group('a pull past the threshold', () {
    testWidgets('re-asks the port with the cache bypassed, once', (
      WidgetTester tester,
    ) async {
      final ({QuizBloc bloc, CountingReadingRepository readings}) fixture =
          quizBlocWith(Result<ScriptureText>.of(liveEnglishQuizPassage));
      await pumpQuiz(tester, bloc: fixture.bloc, disableAnimations: true);
      final int callsBefore = fixture.readings.calls;

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await letRefreshLand(tester);

      expect(fixture.readings.forced, <ReadingLanguage>[
        ReadingLanguage.english,
      ]);
      expect(fixture.readings.calls, callsBefore + 1);
    });

    testWidgets('stays on the question and clears the refreshing flag', (
      WidgetTester tester,
    ) async {
      final ({QuizBloc bloc, CountingReadingRepository readings}) fixture =
          quizBlocWith(Result<ScriptureText>.of(liveEnglishQuizPassage));
      await pumpQuiz(tester, bloc: fixture.bloc, disableAnimations: true);

      final TestGesture gesture = await pull(tester, 200);
      await gesture.up();
      await letRefreshLand(tester);

      expect(fixture.bloc.state.status, QuizStatus.ready);
      expect(fixture.bloc.state.isRefreshing, isFalse);
      expect(
        find.text(liveEnglishQuestion.prompt),
        findsOneWidget,
        reason: 'a refresh replaces the questions, never the screen',
      );
    });
  });

  group('while an answer is in flight', () {
    // `_body` renders `_quiz` for `submitting` as well as `ready`, so the pull
    // surface is on screen while a submit is outstanding. The bloc refuses a
    // refresh then (`status != ready`), so an enabled indicator would animate,
    // complete and do nothing — the gesture lying. This asserts the page
    // disables it, which the forced list alone cannot show: `_refresh`'s own
    // guard returns early either way.
    testWidgets('the gesture is disabled and asks for nothing', (
      WidgetTester tester,
    ) async {
      final _SubmitGatedRepository readings = _SubmitGatedRepository(
        Result<ScriptureText>.of(liveEnglishQuizPassage),
      );
      final QuizBloc bloc = QuizBloc(
        startSession: StartSession(readings),
        refreshSessionQuestions: RefreshSessionQuestions(readings),
        submitAnswer: SubmitAnswer(readings),
      );
      addTearDown(bloc.close);
      await pumpQuiz(tester, bloc: bloc, disableAnimations: true);

      await tester.tap(find.text(liveEnglishQuestion.options['A']!));
      await pumpQuizFrames(tester, 2);
      await tester.tap(find.text(AppLocalizationsEn().quizCheckAnswer));
      await tester.pump();
      await tester.pump();

      // **The gate is released in `finally`, not at the end.** If an assertion
      // throws, `bloc.close()` in the teardown would otherwise wait forever on
      // the held submit — the test would hang instead of failing, which is how
      // a red row becomes a five-minute stall.
      try {
        expect(
          bloc.state.status,
          QuizStatus.submitting,
          reason: 'the setup, asserted: this row is about the submitting arm',
        );
        expect(
          tester
              .widget<EvaPullToRefresh>(find.byType(EvaPullToRefresh))
              .enabled,
          isFalse,
        );

        final TestGesture gesture = await pull(tester, 200);
        await gesture.up();
        await letRefreshLand(tester);

        expect(readings.forced, isEmpty);
      } finally {
        if (!readings.submitGate.isCompleted) {
          readings.submitGate.complete(
            const Left<Failure, SubmitResult>(
              Failure(
                kind: FailureKind.network,
                message: 'held open by the test',
              ),
            ),
          );
        }
      }
      await letRefreshLand(tester);
    });
  });

  group('a pull below the threshold', () {
    testWidgets('asks the port for nothing', (WidgetTester tester) async {
      final ({QuizBloc bloc, CountingReadingRepository readings}) fixture =
          quizBlocWith(Result<ScriptureText>.of(liveEnglishQuizPassage));
      await pumpQuiz(tester, bloc: fixture.bloc, disableAnimations: true);
      final int callsBefore = fixture.readings.calls;

      final TestGesture gesture = await pull(tester, 8);
      await gesture.up();
      await letRefreshLand(tester);

      expect(fixture.readings.forced, isEmpty);
      expect(fixture.readings.calls, callsBefore);
    });
  });
}

/// A port whose `submitAnswer` stays open until the test releases it, so the
/// bloc can be **held** in `QuizStatus.submitting` on screen — a state the
/// immediate counting fake passes through too fast to pull against.
final class _SubmitGatedRepository implements ReadingRepository {
  _SubmitGatedRepository(this.reading);

  final Result<ScriptureText> reading;

  final Completer<Result<SubmitResult>> submitGate =
      Completer<Result<SubmitResult>>();

  /// The languages asked for with `forceRefresh: true`, in order.
  final List<ReadingLanguage> forced = <ReadingLanguage>[];

  @override
  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) forced.add(language);
    return reading;
  }

  @override
  Future<Result<TodayReading>> today({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async => (await todayScripture(
    language: language,
    forceRefresh: forceRefresh,
  )).map((ScriptureText passage) => passage.toTodayReading());

  @override
  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  }) => submitGate.future;
}
