import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CommunionAppBar extends StatelessWidget {
  const CommunionAppBar({
    required this.title,
    required this.isVeiled,
    required this.onToggleVeil,
    this.onBack,
    super.key,
  });

  final String title;

  final bool isVeiled;

  final VoidCallback onToggleVeil;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextTheme text = Theme.of(context).textTheme;
    final TextDirection direction = Directionality.of(context);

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
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: arabicAware(
                  text.titleMedium!.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                  direction,
                ),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconActionButton(
                  icon: Icons.arrow_back_ios_new,
                  iconSize: 16,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  tooltipFamily: tooltipFamily,
                  onPressed: onBack,
                ),

                IconActionButton(
                  icon: Icons.visibility_outlined,
                  iconSize: IconActionButton.pillIconSize,
                  pilled: true,
                  lit: isVeiled,
                  tooltip: context.l10n.leaderboardVeil,
                  tooltipFamily: tooltipFamily,
                  onPressed: onToggleVeil,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
