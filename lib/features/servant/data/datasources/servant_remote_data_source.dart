import 'package:dio/dio.dart';
import 'package:evangelion/features/servant/data/mappers/question_mapper.dart';
import 'package:evangelion/features/servant/data/mappers/report_mapper.dart';
import 'package:evangelion/features/servant/data/mappers/schedule_mapper.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';

final class ServantRemoteDataSource {
  const ServantRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Object?> schedule(ReadingSchedule schedule) async {
    final Response<Object?> response = await _dio.post<Object?>(
      ScheduleMapper.endpoint,
      data: ScheduleMapper.bodyFor(schedule),
      options: Options(contentType: Headers.jsonContentType),
    );
    return response.data;
  }

  Future<Object?> commitQuestions({
    required String readingId,
    required List<QuestionDraft> questions,
  }) async {
    final Response<Object?> response = await _dio.post<Object?>(
      QuestionMapper.commitEndpoint,
      data: QuestionMapper.commitBodyFor(
        readingId: readingId,
        questions: questions,
      ),
      options: Options(contentType: Headers.jsonContentType),
    );
    return response.data;
  }

  Future<Object?> generateAiDraft({required Map<String, Object?> body}) async {
    final Response<Object?> response = await _dio.post<Object?>(
      QuestionMapper.aiGenerateEndpoint,
      data: body,
      options: Options(contentType: Headers.jsonContentType),
    );
    return response.data;
  }

  Future<Object?> dailyReport({
    required int groupId,
    required String date,
  }) async {
    final Response<Object?> response = await _dio.get<Object?>(
      ReportMapper.pathFor(groupId: groupId, date: date),
    );
    return response.data;
  }
}
