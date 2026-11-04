import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';

extension LeaderboardStringsPhrases on AppLocalizations {
  String leaderboardRowAnnouncement(
    LeaderboardRow row, {
    required bool isReader,
    bool isVeiled = false,
    int? displayPosition,
  }) {
    final int position = displayPosition ?? row.rank;

    final String positionText = digits(position);
    final String identity = isVeiled && !isReader
        ? leaderboardWitness(positionText)
        : row.initials;
    return leaderboardRowSemantics(
      row.score,
      digits(row.score),
      row.currentStreak,
      digits(row.currentStreak),
      identity,
      positionText,
      '$isReader',
    );
  }
}
