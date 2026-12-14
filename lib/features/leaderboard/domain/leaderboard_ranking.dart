import 'package:evangelion/core/domain/entities/leaderboard_board.dart';

int leaderboardValueOf(LeaderboardRow row, LeaderboardMetric metric) =>
    switch (metric) {
      LeaderboardMetric.light => row.score,
      LeaderboardMetric.streaks => row.currentStreak,
    };

List<LeaderboardRow> leaderboardOrder(
  List<LeaderboardRow> rows,
  LeaderboardMetric metric,
) {
  final List<LeaderboardRow> ordered = List<LeaderboardRow>.of(rows);
  if (metric == LeaderboardMetric.streaks) {
    ordered.sort((LeaderboardRow a, LeaderboardRow b) {
      final int byStreak = b.currentStreak.compareTo(a.currentStreak);
      return byStreak != 0 ? byStreak : a.rank.compareTo(b.rank);
    });
  }
  return ordered;
}

int leaderboardPositionOf(List<LeaderboardRow> ordered, LeaderboardRow row) {
  final int index = ordered.indexOf(row);
  return index < 0 ? 0 : index + 1;
}

LeaderboardRow? leaderboardReaderRow(
  List<LeaderboardRow> rows, {
  required int? standingRank,
}) {
  if (standingRank == null) return null;
  for (final LeaderboardRow row in rows) {
    if (row.rank == standingRank) return row;
  }
  return null;
}

final class LeaderboardGap {
  const LeaderboardGap({
    required this.aboveName,
    required this.abovePosition,
    required this.gap,
    required this.verses,
  });

  final String aboveName;

  final int abovePosition;

  final int gap;

  final int? verses;
}

LeaderboardGap? leaderboardGapFor({
  required List<LeaderboardRow> ordered,
  required int readerPosition,
  required LeaderboardMetric metric,
}) {
  if (readerPosition <= 1 || readerPosition > ordered.length) return null;
  final LeaderboardRow witness = ordered[readerPosition - 2];
  final LeaderboardRow reader = ordered[readerPosition - 1];
  final int gap =
      leaderboardValueOf(witness, metric) - leaderboardValueOf(reader, metric);

  return LeaderboardGap(
    aboveName: witness.fullName,
    abovePosition: readerPosition - 1,
    gap: gap,

    verses: metric == LeaderboardMetric.light
        ? (gap <= 0 ? 1 : (gap / 15).ceil())
        : null,
  );
}

Duration? resetLeftFor(LeaderboardWindow window, DateTime now) {
  switch (window) {
    case LeaderboardWindow.weekly:
      final int day = now.weekday - DateTime.monday;
      final int days = day == 0 ? 7 : 7 - day;
      final DateTime boundary = DateTime(now.year, now.month, now.day + days);
      return boundary.difference(now);
    case LeaderboardWindow.monthly:
      final DateTime boundary = DateTime(now.year, now.month + 1);
      return boundary.difference(now);
    case LeaderboardWindow.allTime:
      return null;
  }
}
