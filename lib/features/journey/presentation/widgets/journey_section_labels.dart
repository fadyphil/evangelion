import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class JourneyMedalsLabel extends StatelessWidget {
  const JourneyMedalsLabel({
    required this.earned,
    required this.total,
    super.key,
  });

  final int earned;

  final int total;

  static const double gapAbove = 24;

  static const double gapBelow = 10;

  static const double inset = 18;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    return _CarLabel(
      gapAbove: gapAbove,
      leading: strings.journeyMedals,
      trailing: '${strings.digits(earned)} / ${strings.digits(total)}',
    );
  }
}

class JourneyAccountLabel extends StatelessWidget {
  const JourneyAccountLabel({super.key});

  static const double gapAbove = 20;

  @override
  Widget build(BuildContext context) =>
      _CarLabel(gapAbove: gapAbove, leading: context.l10n.journeyAccount);
}

class _CarLabel extends StatelessWidget {
  const _CarLabel({
    required this.gapAbove,
    required this.leading,
    this.trailing,
  });

  final double gapAbove;

  final String leading;

  final String? trailing;

  static const double size = 10.5;

  static const double tracking = 1.68;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    final TextStyle style = arabicAware(
      EvaTypography.monoCaps(colors).copyWith(
        fontSize: size,
        letterSpacing: direction == TextDirection.rtl ? 0 : tracking,
        color: colors.ink2,
      ),
      direction,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        JourneyMedalsLabel.inset,
        gapAbove,
        JourneyMedalsLabel.inset,
        JourneyMedalsLabel.gapBelow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Text(
              monoCapsText(leading, direction),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                monoCapsText(trailing!, direction),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
