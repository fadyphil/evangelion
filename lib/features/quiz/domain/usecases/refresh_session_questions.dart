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

  @override
  Future<Result<RefreshedQuestions>> call(ReadingLanguage params) async {
    final Result<ScriptureText> reading = await _repository.todayScripture(
      language: params,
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
