import 'package:dio/dio.dart';
import 'package:evangelion/features/reading/data/mappers/streak_history_mapper.dart';
import 'package:evangelion/features/reading/data/mappers/streak_summary_mapper.dart';

final class StreakRemoteDataSource {
  const StreakRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Object?> summary() async {
    final Response<Object?> response = await _dio.get<Object?>(
      StreakSummaryMapper.summaryEndpoint,
    );
    return response.data;
  }

  Future<Object?> history() async {
    final Response<Object?> response = await _dio.get<Object?>(
      StreakHistoryMapper.historyEndpoint,
    );
    return response.data;
  }
}
