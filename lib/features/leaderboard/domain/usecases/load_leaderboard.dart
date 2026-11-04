import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'load_leaderboard.freezed.dart';

@freezed
final class LeaderboardQuery with _$LeaderboardQuery {
  const LeaderboardQuery({required this.window, required this.limit});

  final LeaderboardWindow window;

  final int limit;
}

final class LoadLeaderboard
    implements UseCase<LeaderboardQuery, LeaderboardBoard> {
  const LoadLeaderboard(this._repository);

  final LeaderboardRepository _repository;

  @override
  Future<Result<LeaderboardBoard>> call(LeaderboardQuery params) =>
      _repository.board(window: params.window, limit: params.limit);
}
