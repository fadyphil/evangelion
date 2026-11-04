import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generate_ai_draft.freezed.dart';

@freezed
final class GenerateAiDraftParams with _$GenerateAiDraftParams {
  const GenerateAiDraftParams({required this.readingId, required this.type});

  final String readingId;

  final QuestionType type;
}

final class GenerateAiDraft
    implements UseCase<GenerateAiDraftParams, QuestionDraft> {
  const GenerateAiDraft(this._repository);

  final ServantAdminRepository _repository;

  @override
  Future<Result<QuestionDraft>> call(GenerateAiDraftParams params) =>
      _repository.generateAiDraft(
        readingId: params.readingId,
        type: params.type,
      );
}
