import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CommunionSegmentedControls extends StatelessWidget {
  const CommunionSegmentedControls({
    required this.selectedWindow,
    required this.selectedMetric,
    required this.onWindowChanged,
    required this.onMetricChanged,
    super.key,
  });

  final LeaderboardWindow selectedWindow;

  final LeaderboardMetric selectedMetric;

  final ValueChanged<LeaderboardWindow> onWindowChanged;

  final ValueChanged<LeaderboardMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SegmentedControl<LeaderboardWindow>(
          values: LeaderboardWindow.values,
          selected: selectedWindow,
          labelOf: (LeaderboardWindow window) => switch (window) {
            LeaderboardWindow.weekly => strings.leaderboardWindowWeekly,
            LeaderboardWindow.monthly => strings.leaderboardWindowMonthly,
            LeaderboardWindow.allTime => strings.leaderboardWindowAllTime,
          },
          onChanged: onWindowChanged,
          semanticLabel: strings.leaderboardScopeLabel,
        ),
        const SizedBox(height: EvaSpacing.sm),
        SegmentedControl<LeaderboardMetric>(
          values: LeaderboardMetric.values,
          selected: selectedMetric,
          labelOf: (LeaderboardMetric metric) => switch (metric) {
            LeaderboardMetric.light => strings.leaderboardMetricLight,
            LeaderboardMetric.streaks => strings.leaderboardMetricStreaks,
          },
          onChanged: onMetricChanged,
          semanticLabel: strings.leaderboardMetricLabel,
        ),
      ],
    );
  }
}
