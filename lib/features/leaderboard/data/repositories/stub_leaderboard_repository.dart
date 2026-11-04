import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/features/leaderboard/data/mappers/leaderboard_mapper.dart';

final class StubLeaderboardRepository implements LeaderboardRepository {
  const StubLeaderboardRepository();

  static const List<({String id, String name, int score, int streak})>
  _standings = <({String id, String name, int score, int streak})>[
    (
      id: '22222222-2222-2222-2222-222222222222',
      name: 'Peter George (Grade 6)',
      score: 80,
      streak: 12,
    ),
    (
      id: '11111111-1111-1111-1111-111111111111',
      name: 'David Mina (Grade 5)',
      score: 50,
      streak: 21,
    ),
    (
      id: '33333333-3333-3333-3333-333333333333',
      name: 'Mark Anton (Grade 5)',
      score: 30,
      streak: 8,
    ),
    (
      id: '44444444-4444-4444-4444-444444444444',
      name: 'Mariam Botros (Grade 6)',
      score: 20,
      streak: 17,
    ),
    (
      id: '55555555-5555-5555-5555-555555555555',
      name: 'Antonios Farid (Grade 5)',
      score: 10,
      streak: 5,
    ),
  ];

  static const String _readerName = 'David Mina (Grade 5)';

  @override
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  }) async {
    final List<LeaderboardRow> all = <LeaderboardRow>[
      for (int index = 0; index < _standings.length; index++)
        LeaderboardRow(
          rank: index + 1,
          score: _standings[index].score,

          initials: LeaderboardMapper.initialsOf(_standings[index].name),
          userId: _standings[index].id,
          fullName: _standings[index].name,
          currentStreak: _standings[index].streak,
        ),
    ];

    final List<LeaderboardRow> page = all.take(limit).toList();

    return Result<LeaderboardBoard>.of(
      LeaderboardBoard(
        window: window,
        groupId: 3,
        rows: page,
        standing: _standingFor(all),
        cohortSize: LeaderboardMapper.cohortSizeOf(
          reportedTotal: page.length,
          rowsReturned: page.length,
          limit: limit,
        ),
      ),
    );
  }

  LeaderboardStanding? _standingFor(List<LeaderboardRow> all) {
    for (final ({int rank, String name, int score, int streak}) entry
        in <({int rank, String name, int score, int streak})>[
          for (int i = 0; i < _standings.length; i++)
            (
              rank: i + 1,
              name: _standings[i].name,
              score: _standings[i].score,
              streak: _standings[i].streak,
            ),
        ]) {
      if (entry.name == _readerName) {
        return LeaderboardStanding(rank: entry.rank, score: entry.score);
      }
    }
    return null;
  }
}
