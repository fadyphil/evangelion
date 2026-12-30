import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/features/leaderboard/domain/leaderboard_ranking.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CommunionCountdownLine extends StatelessWidget {
  const CommunionCountdownLine({required this.window, this.now, super.key});

  final LeaderboardWindow window;

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    final Duration? left = resetLeftFor(window, now ?? DateTime.now());
    final String lineText;

    if (left == null) {
      lineText = strings.leaderboardNoReset;
    } else {
      final int days = left.inDays;
      final int hours = left.inHours % 24;
      lineText = strings.leaderboardResetsIn(
        strings.digits(days),
        strings.digits(hours),

        strings.leaderboardDayUnit,
        strings.leaderboardHourUnit,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        lineText,
        textAlign: TextAlign.center,

        style: arabicAware(
          EvaTypography.monoCaps(colors)
              .copyWith(fontSize: 11, color: colors.ink2),
          direction,
        ),
      ),
    );
  }
}
