import 'package:dio/dio.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/reading/data/datasources/reading_remote_data_source.dart';
import 'package:evangelion/features/reading/data/mappers/submit_result_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/today_reading_mapper.dart';

final class DioReadingRepository implements ReadingRepository {
  const DioReadingRepository({
    required this.dataSource,
    required this.mapper,
    required this.submits,
    required this.errors,
  });

  final ReadingRemoteDataSource dataSource;

  final TodayReadingMapper mapper;

  final SubmitResultMapper submits;

  final ApiErrorMapper errors;

  /// [forceRefresh] is accepted and **ignored**: this adapter holds no cache, so
  /// there is nothing to bypass. The parameter exists on the port for
  /// `CachedReadingRepository`, which wraps this one — see the port's doc.
  @override
  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async {
    try {
      final Object? body = await dataSource.today(language);
      return mapper.mapScripture(body);
    } on DioException catch (error) {
      return Result<ScriptureText>.left(errors.fromDioException(error));
    }
  }

  @override
  Future<Result<TodayReading>> today({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async => (await todayScripture(
    language: language,
    forceRefresh: forceRefresh,
  )).map((ScriptureText scripture) => scripture.toTodayReading());

  @override
  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  }) async {
    try {
      final Object? body = await dataSource.submit(
        readingId: readingId,
        questionId: questionId,
        answer: answer,
      );
      return submits.map(body);
    } on DioException catch (error) {
      return Result<SubmitResult>.left(errors.fromDioException(error));
    }
  }
}
