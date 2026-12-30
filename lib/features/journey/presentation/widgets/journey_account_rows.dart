import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class JourneyAccountRows extends StatelessWidget {
  const JourneyAccountRows({
    required this.onOpenBoard,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenBoard;

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _AccountRow(title: strings.journeyRowBoard, onTap: onOpenBoard),
        _AccountRow(title: strings.journeyRowSettings, onTap: onOpenSettings),

        _AccountRow(title: strings.journeyRowShare, dead: true),

        _AccountRow(title: strings.journeyRowPlans, dead: true),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.title, this.onTap, this.dead = false});

  final String title;

  final VoidCallback? onTap;

  final bool dead;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;

    final bool enabled = onTap != null;

    final Widget row = SettingsTile(
      title: title,
      trailing: ExcludeSemantics(
        child: Text(
          '›',
          style: TextStyle(
            fontFamily: EvaTypography.monoFamily,
            fontSize: 11,
            color: colors.ink2,
          ),
        ),
      ),
      onTap: onTap,
    );

    if (enabled) return row;

    return Semantics(
      button: true,
      enabled: false,
      label: '$title — ${strings.journeyUnavailableSuffix}',
      excludeSemantics: true,
      child: Opacity(opacity: kEvaButtonDisabledOpacity, child: row),
    );
  }
}
