import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/usecases/commit_questions.dart';
import 'package:evangelion/features/servant/domain/usecases/generate_ai_draft.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_authoring_cubit.freezed.dart';

enum QuestionAuthoringStatus { ready, working, draftFailed, commitFailed }

enum QuestionAuthoringFormError {
  missingReadingId,

  emptyPrompt,

  emptyCorrectAnswer,

  invalidNumber,

  draftForAnotherReading,
}

@Freezed(copyWith: false)
final class QuestionAuthoringState with _$QuestionAuthoringState {
  const QuestionAuthoringState({
    required this.status,
    this.readingId = '',
    this.draft,
    this.draftReadingId,
    this.commitResult,
    this.failure,
    this.formError,
    this.pointsText = '10',
    this.sortOrderText = '1',
  });

  final QuestionAuthoringStatus status;

  final String readingId;

  final QuestionDraft? draft;

  final String? draftReadingId;

  final CommitResult? commitResult;

  final Failure? failure;

  final QuestionAuthoringFormError? formError;

  final String pointsText;

  final String sortOrderText;
}

class QuestionAuthoringCubit extends Cubit<QuestionAuthoringState> {
  QuestionAuthoringCubit({
    required this.generateAiDraft,
    required this.commitQuestions,
  }) : super(
         const QuestionAuthoringState(status: QuestionAuthoringStatus.ready),
       );

  final GenerateAiDraft generateAiDraft;

  final CommitQuestions commitQuestions;

  static const QuestionDraft blankDraft = QuestionDraft(
    type: QuestionType.mcq,
    promptAr: '',
    promptEn: '',
    options: <String, QuestionOption>{},
    correctAnswer: '',
    pointsValue: 10,
    sortOrder: 1,
    isApproved: true,
  );

  void setReadingId(String id) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: id,
      draft: state.draft,
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setType(QuestionType type) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: (state.draft ?? blankDraft).copyWith(type: type),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setPromptAr(String text) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: (state.draft ?? blankDraft).copyWith(promptAr: text),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setPromptEn(String text) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: (state.draft ?? blankDraft).copyWith(promptEn: text),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setCorrectAnswer(String answer) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: (state.draft ?? blankDraft).copyWith(correctAnswer: answer),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setPointsText(String text) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: _draftWithPoints(text),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: text,
      sortOrderText: state.sortOrderText,
    ),
  );

  void setSortOrderText(String text) => emit(
    QuestionAuthoringState(
      status: state.status,
      readingId: state.readingId,
      draft: _draftWithOrder(text),
      draftReadingId: state.draftReadingId,
      commitResult: state.commitResult,
      failure: state.failure,
      pointsText: state.pointsText,
      sortOrderText: text,
    ),
  );

  QuestionDraft _draftWithPoints(String text) {
    final QuestionDraft draft = state.draft ?? blankDraft;
    final int? points = int.tryParse(text.trim());
    if (points == null) return draft;
    return draft.copyWith(pointsValue: points);
  }

  QuestionDraft _draftWithOrder(String text) {
    final QuestionDraft draft = state.draft ?? blankDraft;
    final int? order = int.tryParse(text.trim());
    if (order == null) return draft;
    return draft.copyWith(sortOrder: order);
  }

  void addOption(String letter) {
    final QuestionDraft draft = state.draft ?? blankDraft;
    if (draft.options.containsKey(letter)) return;
    emit(
      QuestionAuthoringState(
        status: state.status,
        readingId: state.readingId,
        draft: draft.copyWith(
          options: <String, QuestionOption>{
            ...draft.options,
            letter: const QuestionOption(ar: '', en: ''),
          },
        ),
        draftReadingId: state.draftReadingId,
        commitResult: state.commitResult,
        failure: state.failure,
        pointsText: state.pointsText,
        sortOrderText: state.sortOrderText,
      ),
    );
  }

  void removeOption(String letter) {
    final QuestionDraft? draft = state.draft;
    if (draft == null) return;
    if (!draft.options.containsKey(letter)) return;
    emit(
      QuestionAuthoringState(
        status: state.status,
        readingId: state.readingId,
        draft: draft.copyWith(
          options: <String, QuestionOption>{
            for (final MapEntry<String, QuestionOption> entry
                in draft.options.entries)
              if (entry.key != letter) entry.key: entry.value,
          },
        ),
        draftReadingId: state.draftReadingId,
        commitResult: state.commitResult,
        failure: state.failure,
        pointsText: state.pointsText,
        sortOrderText: state.sortOrderText,
      ),
    );
  }

  void setOptionText(
    String letter, {
    required bool arabic,
    required String text,
  }) {
    final QuestionDraft draft = state.draft ?? blankDraft;

    final QuestionOption option =
        draft.options[letter] ?? const QuestionOption(ar: '', en: '');
    emit(
      QuestionAuthoringState(
        status: state.status,
        readingId: state.readingId,
        draft: draft.copyWith(
          options: <String, QuestionOption>{
            ...draft.options,
            letter: arabic
                ? option.copyWith(ar: text)
                : option.copyWith(en: text),
          },
        ),
        draftReadingId: state.draftReadingId,
        commitResult: state.commitResult,
        failure: state.failure,
        pointsText: state.pointsText,
        sortOrderText: state.sortOrderText,
      ),
    );
  }

  Future<void> requestDraft() async {
    final String readingId = state.readingId.trim();
    if (readingId.isEmpty) {
      _refuse(QuestionAuthoringFormError.missingReadingId);
      return;
    }
    if (state.status == QuestionAuthoringStatus.working) return;

    final QuestionType type = state.draft?.type ?? QuestionType.mcq;

    emit(
      QuestionAuthoringState(
        status: QuestionAuthoringStatus.working,
        readingId: state.readingId,
        draft: state.draft,
        draftReadingId: state.draftReadingId,
        pointsText: state.pointsText,
        sortOrderText: state.sortOrderText,
      ),
    );
    final Result<QuestionDraft> result = await generateAiDraft(
      GenerateAiDraftParams(readingId: readingId, type: type),
    );

    if (!_formStillDescribes(readingId, type)) {
      _emitDropped();
      return;
    }

    switch (result) {
      case Right<Failure, QuestionDraft>(:final QuestionDraft value):
        emit(
          QuestionAuthoringState(
            status: QuestionAuthoringStatus.ready,
            readingId: state.readingId,
            draft: value,

            draftReadingId: readingId,
            pointsText: state.pointsText,
            sortOrderText: state.sortOrderText,
          ),
        );
      case Left<Failure, QuestionDraft>(value: final Failure failure):
        emit(
          QuestionAuthoringState(
            status: QuestionAuthoringStatus.draftFailed,
            readingId: state.readingId,
            draft: state.draft,
            draftReadingId: state.draftReadingId,
            failure: failure,
            pointsText: state.pointsText,
            sortOrderText: state.sortOrderText,
          ),
        );
    }
  }

  bool _formStillDescribes(String readingId, QuestionType type) {
    if (state.readingId.trim() != readingId) return false;
    return (state.draft?.type ?? QuestionType.mcq) == type;
  }

  void _emitDropped() => emit(
    QuestionAuthoringState(
      status: QuestionAuthoringStatus.ready,
      readingId: state.readingId,
      draft: state.draft,
      draftReadingId: state.draftReadingId,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );

  Future<void> commit() async {
    final String readingId = state.readingId.trim();
    if (readingId.isEmpty) {
      _refuse(QuestionAuthoringFormError.missingReadingId);
      return;
    }

    final String? draftReading = state.draftReadingId;
    if (draftReading != null && draftReading != readingId) {
      _refuse(QuestionAuthoringFormError.draftForAnotherReading);
      return;
    }
    final QuestionDraft? draft = state.draft;
    if (draft == null ||
        draft.promptAr.trim().isEmpty ||
        draft.promptEn.trim().isEmpty) {
      _refuse(QuestionAuthoringFormError.emptyPrompt);
      return;
    }
    if (draft.correctAnswer.trim().isEmpty) {
      _refuse(QuestionAuthoringFormError.emptyCorrectAnswer);
      return;
    }
    final int? points = int.tryParse(state.pointsText.trim());
    final int? order = int.tryParse(state.sortOrderText.trim());
    if (points == null || order == null) {
      _refuse(QuestionAuthoringFormError.invalidNumber);
      return;
    }
    if (state.status == QuestionAuthoringStatus.working) return;

    emit(
      QuestionAuthoringState(
        status: QuestionAuthoringStatus.working,
        readingId: state.readingId,
        draft: state.draft,
        draftReadingId: state.draftReadingId,
        pointsText: state.pointsText,
        sortOrderText: state.sortOrderText,
      ),
    );
    final Result<CommitResult> result = await commitQuestions(
      CommitQuestionsParams(
        readingId: readingId,
        questions: <QuestionDraft>[draft],
      ),
    );
    switch (result) {
      case Right<Failure, CommitResult>(:final CommitResult value):
        emit(
          QuestionAuthoringState(
            status: QuestionAuthoringStatus.ready,
            readingId: state.readingId,
            draft: state.draft,
            draftReadingId: state.draftReadingId,
            commitResult: value,
            pointsText: state.pointsText,
            sortOrderText: state.sortOrderText,
          ),
        );
      case Left<Failure, CommitResult>(value: final Failure failure):
        emit(
          QuestionAuthoringState(
            status: QuestionAuthoringStatus.commitFailed,
            readingId: state.readingId,
            draft: state.draft,
            draftReadingId: state.draftReadingId,
            failure: failure,
            pointsText: state.pointsText,
            sortOrderText: state.sortOrderText,
          ),
        );
    }
  }

  Future<void> retry() async {
    if (state.status == QuestionAuthoringStatus.commitFailed) {
      await commit();
      return;
    }
    await requestDraft();
  }

  void _refuse(QuestionAuthoringFormError error) => emit(
    QuestionAuthoringState(
      status: QuestionAuthoringStatus.ready,
      readingId: state.readingId,
      draft: state.draft,
      draftReadingId: state.draftReadingId,
      formError: error,
      pointsText: state.pointsText,
      sortOrderText: state.sortOrderText,
    ),
  );
}
