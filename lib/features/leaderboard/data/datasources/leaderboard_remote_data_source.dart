import 'package:dio/dio.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/features/leaderboard/data/mappers/leaderboard_mapper.dart';

final class LeaderboardRemoteDataSource {
  const LeaderboardRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Object?> board({
    required LeaderboardWindow window,
    required int limit,
  }) async {
    final Response<Object?> response = await _dio.get<Object?>(
      LeaderboardMapper.pathFor(window: window, limit: limit),
    );
    return response.data;
  }
}
