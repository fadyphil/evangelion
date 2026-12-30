import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/features/leaderboard/domain/leaderboard_ranking.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CommunionYouCard extends StatelessWidget {
  const CommunionYouCard({
    required this.readerRow,
    required this.sortedRows,
    required this.metric,
    required this.isVeiled,
    this.standing,
    this.fallbackName,
    super.key,
  });

  final LeaderboardRow? readerRow;

  final List<LeaderboardRow> sortedRows;

  final LeaderboardMetric metric;

  final bool isVeiled;

  final LeaderboardStanding? standing;

  final String? fallbackName;

  static String _initialsOf(String name) {
    final List<String> tokens = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String token) => token.isNotEmpty)
        .toList();

    if (tokens.isEmpty) return '?';
    if (tokens.length == 1) return _initialOf(tokens.first);
    return '${_initialOf(tokens.first)}${_initialOf(tokens.last)}';
  }

  static String _initialOf(String token) => token.runes.isEmpty
      ? '?'
      : String.fromCharCode(token.runes.first).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextTheme text = Theme.of(context).textTheme;
    final TextDirection direction = Directionality.of(context);

    final LeaderboardRow? row = readerRow;

    final int position = row == null
        ? 0
        : leaderboardPositionOf(sortedRows, row);

    final String name = row?.fullName ?? fallbackName ?? strings.leaderboardYou;
    final String initials = row?.initials ?? _initialsOf(name);

    final String label;
    final String? valueText;
    if (position > 0 && row != null) {
      label = strings.digits(position);
      valueText = strings.digits(leaderboardValueOf(row, metric));
    } else if (standing case LeaderboardStanding(
      rank: final int rank,
      score: final int score,
    )) {
      if (metric == LeaderboardMetric.light) {
        label = strings.digits(rank);
        valueText = strings.digits(score);
      } else {
        label =
            '${strings.leaderboardUnranked} · ${strings.leaderboardMetricStreaks}';
        valueText = null;
      }
    } else {
      label = strings.leaderboardUnranked;
      valueText = null;
    }

    String? gapSentence;
    final LeaderboardGap? gapInfo = position > 0
        ? leaderboardGapFor(
            ordered: sortedRows,
            readerPosition: position,
            metric: metric,
          )
        : null;

    if (gapInfo != null) {
      final String aboveName = isVeiled
          ? strings.leaderboardWitness(strings.digits(gapInfo.abovePosition))
          : gapInfo.aboveName;

      final String gapBase = strings.leaderboardGapLine(
        aboveName,
        strings.digits(gapInfo.gap),
      );

      if (gapInfo.verses != null) {
        final String passText = strings.leaderboardPassHint(
          strings.digits(gapInfo.verses!),
        );
        gapSentence = '$gapBase · $passText';
      } else {
        gapSentence = gapBase;
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: colors.ember.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.emberInk.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.ember.withValues(alpha: 0.25),
                  border: Border.all(color: colors.emberInk, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.emberInk,
                  ),
                ),
              ),
              const SizedBox(width: EvaSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '$name · ${strings.leaderboardYou}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: arabicAware(
                        text.bodyMedium!.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                        direction,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,

                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: arabicAware(
                        EvaTypography.monoCaps(colors).copyWith(
                          fontSize: 11,
                          color: colors.emberInk,
                          fontWeight: FontWeight.w600,
                        ),
                        direction,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: EvaSpacing.sm),

              if (valueText != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FourPointedStar(size: 11, color: colors.emberInk),
                    const SizedBox(width: 4),
                    Text(
                      valueText,
                      style: arabicAware(
                        EvaTypography.monoCaps(colors).copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.emberInk,
                        ),
                        direction,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (gapSentence != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              gapSentence,
              style: arabicAware(
                EvaTypography.monoCaps(colors)
                    .copyWith(fontSize: 11, color: colors.ink2),
                direction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
