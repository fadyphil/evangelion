import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_answer.freezed.dart';

@freezed
final class SubmitAnswerParams with _$SubmitAnswerParams {
  const SubmitAnswerParams({
    required this.readingId,
    required this.questionId,
    required this.answer,
  });

  final String readingId;

  final String questionId;

  final String answer;
}

final class SubmitAnswer implements UseCase<SubmitAnswerParams, SubmitResult> {
  const SubmitAnswer(this._repository);

  final ReadingRepository _repository;

  @override
  Future<Result<SubmitResult>> call(SubmitAnswerParams params) =>
      _repository.submitAnswer(
        readingId: params.readingId,
        questionId: params.questionId,
        answer: params.answer,
      );
}
