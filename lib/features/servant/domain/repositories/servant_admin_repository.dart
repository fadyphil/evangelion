import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';

abstract interface class ServantAdminRepository {
  Future<Result<ScheduleResult>> scheduleReading(ReadingSchedule schedule);

  Future<Result<CommitResult>> commitQuestions({
    required String readingId,
    required List<QuestionDraft> questions,
  });

  Future<Result<QuestionDraft>> generateAiDraft({
    required String readingId,
    required QuestionType type,
  });
}
