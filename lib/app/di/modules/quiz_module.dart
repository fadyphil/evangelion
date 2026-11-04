import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/features/quiz/domain/usecases/refresh_session_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/start_session.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:injectable/injectable.dart';

@module
abstract class QuizModule {
  @lazySingleton
  StartSession get startSession => StartSession(getIt<ReadingRepository>());

  @lazySingleton
  RefreshSessionQuestions get refreshSessionQuestions =>
      RefreshSessionQuestions(getIt<ReadingRepository>());

  @lazySingleton
  SubmitAnswer get submitAnswer => SubmitAnswer(getIt<ReadingRepository>());
}
