import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/quiz_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/features/quiz/domain/refreshed_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/refresh_session_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/start_session.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_bloc.freezed.dart';

enum QuizStatus { loading, ready, submitting, failed }

enum QuizCta { none, check, next, seeResults }

@freezed
sealed class QuizEvent with _$QuizEvent {
  const QuizEvent._();
}

@freezed
final class QuizStarted extends QuizEvent with _$QuizStarted {
  const QuizStarted(this.language) : super._();

  final ReadingLanguage language;
}

@freezed
final class QuizRetried extends QuizEvent with _$QuizRetried {
  const QuizRetried(this.language) : super._();

  final ReadingLanguage language;
}

@freezed
final class QuizOptionSelected extends QuizEvent with _$QuizOptionSelected {
  const QuizOptionSelected(this.letter) : super._();

  final String letter;
}

@freezed
final class QuizAnswerChecked extends QuizEvent with _$QuizAnswerChecked {
  const QuizAnswerChecked() : super._();
}

@freezed
final class QuizAdvanced extends QuizEvent with _$QuizAdvanced {
  const QuizAdvanced() : super._();
}

@Freezed(copyWith: false)
final class QuizState with _$QuizState {
  const QuizState({
    this.status = QuizStatus.loading,
    this.session,
    this.currentIndex = 0,
    this.failure,
    this.lastResult,
  });

  final QuizStatus status;

  final QuizSession? session;

  final int currentIndex;

  final Failure? failure;

  final SubmitResult? lastResult;

  QuizAnswer? get currentAnswer => session?.answerAt(currentIndex);

  bool get isEmpty => session?.isEmpty ?? true;

  QuizCta get cta {
    if (status != QuizStatus.ready) return QuizCta.none;
    final QuizAnswer? answer = currentAnswer;
    if (answer == null) return QuizCta.none;
    if (answer.isAnswerable) return QuizCta.check;
    if (answer.isOpen) return QuizCta.none;
    if (!isLastQuestion) return QuizCta.next;

    return lastResult == null ? QuizCta.none : QuizCta.seeResults;
  }

  bool get isSessionFinished {
    final QuizAnswer? answer = currentAnswer;
    return cta == QuizCta.none && answer != null && !answer.isOpen;
  }

  bool get isLastQuestion {
    final QuizSession? session = this.session;
    if (session == null || session.questionCount == 0) return true;
    return currentIndex >= session.questionCount - 1;
  }

  @override
  String toString() =>
      'QuizState(${status.name}, index: $currentIndex, '
      'answered: ${session?.answeredCount ?? 0}/${session?.questionCount ?? 0})';
}

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc({
    required StartSession startSession,
    required RefreshSessionQuestions refreshSessionQuestions,
    required SubmitAnswer submitAnswer,
  }) : this._(startSession, refreshSessionQuestions, submitAnswer);

  QuizBloc._(
    this._startSession,
    this._refreshSessionQuestions,
    this._submitAnswer,
  ) : super(const QuizState()) {
    on<QuizStarted>(_onStarted);
    on<QuizRetried>(_onRetried);
    on<QuizOptionSelected>(_onSelected);
    on<QuizAnswerChecked>(_onChecked);
    on<QuizAdvanced>(_onAdvanced);
  }

  final StartSession _startSession;
  final RefreshSessionQuestions _refreshSessionQuestions;
  final SubmitAnswer _submitAnswer;

  Future<void> _onStarted(QuizStarted event, Emitter<QuizState> emit) async {
    final SubmitResult? before = state.lastResult;
    emit(QuizState(lastResult: before));
    _emitReading(await _startSession(event.language), before, emit);
  }

  Future<void> _onRetried(QuizRetried event, Emitter<QuizState> emit) async {
    if (state.status != QuizStatus.failed) return;

    final QuizSession? before = state.session;
    final int beforeIndex = state.currentIndex;

    emit(QuizState(lastResult: state.lastResult));

    final Result<RefreshedOutcome> refreshed = await _refreshSessionQuestions(
      event.language,
    );
    switch (refreshed) {
      case Right<Failure, RefreshedOutcome>(:final RefreshedOutcome value):
        emit(
          QuizState(
            status: QuizStatus.ready,

            session: before == null
                ? QuizSession.fromQuestions(
                    readingId: value.readingId,
                    reference: value.reference,
                    pointsEarnedToday: value.pointsEarnedToday,
                    questions: value.questions,
                  )
                : before.withQuestions(
                    readingId: value.readingId,
                    reference: value.reference,
                    questions: value.questions,
                  ),

            currentIndex: _clamp(beforeIndex, value.questionCount),
            lastResult: state.lastResult,
          ),
        );
      case Left<Failure, RefreshedOutcome>(value: final failure):
        emit(QuizState(status: QuizStatus.failed, failure: failure));
    }
  }

  void _onSelected(QuizOptionSelected event, Emitter<QuizState> emit) {
    final QuizAnswer? answer = state.currentAnswer;
    if (state.status != QuizStatus.ready || answer == null) return;
    if (!answer.isOpen) return;

    if (!answer.isAnswerable && answer.selectedLetter == event.letter) return;
    emit(
      QuizState(
        status: QuizStatus.ready,
        session: state.session!.withAnswerAt(
          state.currentIndex,
          answer.withSelection(event.letter),
        ),
        currentIndex: state.currentIndex,
        lastResult: state.lastResult,
      ),
    );
  }

  Future<void> _onChecked(
    QuizAnswerChecked event,
    Emitter<QuizState> emit,
  ) async {
    final QuizAnswer? answer = state.currentAnswer;
    if (state.status != QuizStatus.ready || answer == null) return;
    if (!answer.isAnswerable) return;

    final QuizSession session = state.session!;
    emit(
      QuizState(
        status: QuizStatus.submitting,
        session: session,
        currentIndex: state.currentIndex,
        lastResult: state.lastResult,
      ),
    );

    final Result<SubmitResult> result = await _submitAnswer(
      SubmitAnswerParams(
        readingId: session.readingId,
        questionId: answer.question.id,
        answer: answer.selectedLetter!,
      ),
    );

    switch (result) {
      case Right<Failure, SubmitResult>(:final SubmitResult value):
        emit(
          QuizState(
            status: QuizStatus.ready,
            session: session.withAnswerAt(
              state.currentIndex,
              answer.withVerdict(value),
            ),
            currentIndex: state.currentIndex,
            lastResult: value,
          ),
        );
      case Left<Failure, SubmitResult>(value: final failure):
        emit(
          QuizState(
            status: QuizStatus.failed,
            session: session,
            currentIndex: state.currentIndex,
            failure: failure,
            lastResult: state.lastResult,
          ),
        );
    }
  }

  void _onAdvanced(QuizAdvanced event, Emitter<QuizState> emit) {
    if (state.status != QuizStatus.ready) return;
    final QuizAnswer? answer = state.currentAnswer;
    if (answer == null) return;
    if (answer.isOpen) return;

    final QuizSession? session = state.session;
    if (session == null) return;

    final int next = state.currentIndex + 1;

    if (next >= session.questionCount) return;

    emit(
      QuizState(
        status: QuizStatus.ready,
        session: session,
        currentIndex: next,
        lastResult: state.lastResult,
      ),
    );
  }

  void _emitReading(
    Result<QuizSession> result,
    SubmitResult? lastResult,
    Emitter<QuizState> emit,
  ) {
    emit(
      result.fold<QuizState>(
        (Failure failure) =>
            QuizState(status: QuizStatus.failed, failure: failure),
        (QuizSession value) => QuizState(
          status: QuizStatus.ready,
          session: value,
          lastResult: lastResult,
        ),
      ),
    );
  }

  static int _clamp(int index, int count) =>
      count <= 0 ? 0 : index.clamp(0, count - 1);
}

typedef RefreshedOutcome = RefreshedQuestions;
