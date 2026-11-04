import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';

abstract interface class LeaderboardRepository {
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  });
}
