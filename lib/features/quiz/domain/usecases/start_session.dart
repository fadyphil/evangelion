import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/quiz_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class StartSession implements UseCase<ReadingLanguage, QuizSession> {
  const StartSession(this._repository);

  final ReadingRepository _repository;

  @override
  Future<Result<QuizSession>> call(ReadingLanguage params) async {
    final Result<ScriptureText> reading = await _repository.todayScripture(
      language: params,
    );

    return reading.map(
      (ScriptureText scripture) => QuizSession.fromQuestions(
        readingId: scripture.readingId,
        reference: scripture.reference,
        pointsEarnedToday: scripture.pointsEarnedToday,
        questions: scripture.questions,
      ),
    );
  }
}
