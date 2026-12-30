import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/quiz/domain/refreshed_questions.dart';

final class RefreshSessionQuestions
    implements UseCase<ReadingLanguage, RefreshedQuestions> {
  const RefreshSessionQuestions(this._repository);

  final ReadingRepository _repository;

  /// **Forced**, and that is the point of this use case: the backend has no
  /// `GET /readings/:id` (AGENT_CONTEXT §5 trap 11), so a second read is the only
  /// way to obtain fresh `already_answered` flags. A cache hit would return the
  /// flags the reader is trying to catch up with, which is the one thing this
  /// call must not do.
  @override
  Future<Result<RefreshedQuestions>> call(ReadingLanguage params) async {
    final Result<ScriptureText> reading = await _repository.todayScripture(
      language: params,
      forceRefresh: true,
    );
    return reading.map(
      (ScriptureText scripture) => RefreshedQuestions(
        readingId: scripture.readingId,
        reference: scripture.reference,
        pointsEarnedToday: scripture.pointsEarnedToday,
        questions: scripture.questions,
      ),
    );
  }
}
