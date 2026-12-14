import 'package:dio/dio.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/reading/data/datasources/streak_remote_data_source.dart';
import 'package:evangelion/features/reading/data/mappers/streak_history_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/streak_summary_mapper.dart';

final class DioStreakRepository implements StreakRepository {
  const DioStreakRepository({
    required this.dataSource,
    required this.mapper,
    required this.historyMapper,
    required this.errors,
  });

  final StreakRemoteDataSource dataSource;

  final StreakSummaryMapper mapper;

  final StreakHistoryMapper historyMapper;

  final ApiErrorMapper errors;

  @override
  Future<Result<StreakSummary>> summary() async {
    try {
      final Object? body = await dataSource.summary();
      return mapper.map(body);
    } on DioException catch (error) {
      return Result<StreakSummary>.left(errors.fromDioException(error));
    }
  }

  @override
  Future<Result<List<StreakHistoryEntry>>> history() async {
    try {
      final Object? body = await dataSource.history();
      return historyMapper.map(body);
    } on DioException catch (error) {
      return Result<List<StreakHistoryEntry>>.left(
        errors.fromDioException(error),
      );
    }
  }
}
