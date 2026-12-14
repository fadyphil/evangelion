import 'package:dio/dio.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/servant/data/datasources/servant_remote_data_source.dart';
import 'package:evangelion/features/servant/data/mappers/question_mapper.dart';
import 'package:evangelion/features/servant/data/mappers/schedule_mapper.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';
import 'package:fpdart/fpdart.dart';

final class DioServantAdminRepository implements ServantAdminRepository {
  const DioServantAdminRepository({
    required this.dataSource,
    required this.scheduleMapper,
    required this.questionMapper,
    required this.errors,
  });

  final ServantRemoteDataSource dataSource;

  final ScheduleMapper scheduleMapper;

  final QuestionMapper questionMapper;

  final ApiErrorMapper errors;

  @override
  Future<Result<ScheduleResult>> scheduleReading(
    ReadingSchedule schedule,
  ) async {
    try {
      final Object? body = await dataSource.schedule(schedule);
      return scheduleMapper.mapScheduleResult(body);
    } on DioException catch (error) {
      return Result<ScheduleResult>.left(errors.fromDioException(error));
    }
  }

  @override
  Future<Result<CommitResult>> commitQuestions({
    required String readingId,
    required List<QuestionDraft> questions,
  }) async {
    try {
      final Object? body = await dataSource.commitQuestions(
        readingId: readingId,
        questions: questions,
      );
      return questionMapper.mapCommitResult(body);
    } on DioException catch (error) {
      return Result<CommitResult>.left(errors.fromDioException(error));
    }
  }

  @override
  Future<Result<QuestionDraft>> generateAiDraft({
    required String readingId,
    required QuestionType type,
  }) async {
    final Result<Map<String, Object?>> body = QuestionMapper.aiGenerateBodyFor(
      readingId: readingId,
      type: type,
    );
    if (body case Left<Failure, Map<String, Object?>>(value: final failure)) {
      return Result<QuestionDraft>.left(failure);
    }
    try {
      final Object? raw = await dataSource.generateAiDraft(
        body: body.getOrElse((_) => const <String, Object?>{}),
      );
      return questionMapper.mapDraft(raw);
    } on DioException catch (error) {
      return Result<QuestionDraft>.left(errors.fromDioException(error));
    }
  }
}
