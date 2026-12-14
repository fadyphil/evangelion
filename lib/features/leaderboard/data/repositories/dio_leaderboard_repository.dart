import 'package:dio/dio.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/leaderboard/data/datasources/leaderboard_remote_data_source.dart';
import 'package:evangelion/features/leaderboard/data/mappers/leaderboard_mapper.dart';

final class DioLeaderboardRepository implements LeaderboardRepository {
  const DioLeaderboardRepository({
    required this.dataSource,
    required this.mapper,
    required this.errors,
  });

  final LeaderboardRemoteDataSource dataSource;

  final LeaderboardMapper mapper;

  final ApiErrorMapper errors;

  @override
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  }) async {
    try {
      final Object? body = await dataSource.board(window: window, limit: limit);
      return mapper.map(body, limit: limit);
    } on DioException catch (error) {
      return Result<LeaderboardBoard>.left(errors.fromDioException(error));
    }
  }
}
