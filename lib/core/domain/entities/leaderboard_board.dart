import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_board.freezed.dart';

enum LeaderboardWindow {
  weekly('weekly'),

  monthly('monthly'),

  allTime('all_time');

  const LeaderboardWindow(this.code);

  final String code;

  static LeaderboardWindow? fromCode(String code) => switch (code) {
    'weekly' => weekly,
    'monthly' => monthly,
    'all_time' => allTime,
    _ => null,
  };
}

enum LeaderboardMetric { light, streaks }

@freezed
final class LeaderboardRow with _$LeaderboardRow {
  const LeaderboardRow({
    required this.rank,
    required this.score,
    required this.initials,
    required this.userId,
    required this.fullName,
    required this.currentStreak,
  });

  final int rank;

  final int score;

  final String initials;

  final String userId;

  final String fullName;

  final int currentStreak;

  @override
  String toString() =>
      'LeaderboardRow(rank: $rank, score: $score, '
      'currentStreak: $currentStreak)';
}

@freezed
final class LeaderboardStanding with _$LeaderboardStanding {
  const LeaderboardStanding({required this.rank, required this.score});

  final int? rank;

  final int score;
}

@freezed
final class LeaderboardBoard with _$LeaderboardBoard {
  const LeaderboardBoard({
    required this.window,
    required this.groupId,
    required this.rows,
    required this.standing,
    required this.cohortSize,
  });

  final LeaderboardWindow window;

  final int groupId;

  final List<LeaderboardRow> rows;

  final int? cohortSize;

  final LeaderboardStanding? standing;

  @override
  String toString() =>
      'LeaderboardBoard(window: ${window.name}, groupId: $groupId, '
      'cohortSize: $cohortSize, standing: $standing)';
}
