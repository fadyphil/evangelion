import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class JourneyAppBar extends StatelessWidget {
  const JourneyAppBar({
    required this.onOpenBoard,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenBoard;

  final VoidCallback onOpenSettings;

  static const double leadingSpacerWidth = 68;

  static const double gearIconSize = 12;

  static const double titleSize = 15;

  static const double titleTracking = -0.15;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextTheme text = Theme.of(context).textTheme;
    final TextDirection direction = Directionality.of(context);
    final AppLocalizations strings = context.l10n;

    final String tooltipFamily = arabicAwareFamily(
      direction,
      EvaTypography.uiFamily,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            FractionallySizedBox(
              widthFactor: 0.52,
              child: Text(
                strings.journeyTitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: arabicAware(
                  text.titleMedium!.copyWith(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: titleTracking,
                    color: colors.ink,
                  ),
                  direction,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const SizedBox(width: JourneyAppBar.leadingSpacerWidth),

                Row(
                  children: <Widget>[
                    IconActionButton(
                      icon: Icons.emoji_events,

                      iconSize: IconActionButton.pillIconSize,
                      pilled: true,
                      tooltip: strings.journeyRowBoard,
                      tooltipFamily: tooltipFamily,
                      onPressed: onOpenBoard,
                    ),
                    const SizedBox(width: 8),
                    IconActionButton(
                      icon: Icons.settings,
                      iconSize: JourneyAppBar.gearIconSize,
                      pilled: true,
                      tooltip: strings.journeyRowSettings,
                      tooltipFamily: tooltipFamily,
                      onPressed: onOpenSettings,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
