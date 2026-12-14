import 'package:dio/dio.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/features/reading/data/mappers/submit_result_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/today_reading_mapper.dart';

final class ReadingRemoteDataSource {
  const ReadingRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Object?> today(ReadingLanguage language) async {
    final Response<Object?> response = await _dio.get<Object?>(
      TodayReadingMapper.pathFor(language),
    );
    return response.data;
  }

  Future<Object?> submit({
    required String readingId,
    required String questionId,
    required String answer,
  }) async {
    final Response<Object?> response = await _dio.post<Object?>(
      SubmitResultMapper.submitPathFor(readingId),
      data: <String, Object?>{'question_id': questionId, 'answer': answer},
      options: Options(contentType: Headers.jsonContentType),
    );
    return response.data;
  }
}
