import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'commit_questions.freezed.dart';

@freezed
final class CommitQuestionsParams with _$CommitQuestionsParams {
  const CommitQuestionsParams({
    required this.readingId,
    required this.questions,
  });

  final String readingId;

  final List<QuestionDraft> questions;
}

final class CommitQuestions
    implements UseCase<CommitQuestionsParams, CommitResult> {
  const CommitQuestions(this._repository);

  final ServantAdminRepository _repository;

  @override
  Future<Result<CommitResult>> call(CommitQuestionsParams params) =>
      _repository.commitQuestions(
        readingId: params.readingId,
        questions: params.questions,
      );
}
