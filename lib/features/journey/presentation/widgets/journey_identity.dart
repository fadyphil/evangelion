import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class JourneyReaderName extends StatelessWidget {
  const JourneyReaderName({required this.name, super.key});

  final String name;

  static const double size = 22;

  static const double sizeArabic = 19;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Text(
      name,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: arabicAware(
        EvaTypography.textTheme(colors).headlineSmall!.copyWith(
          fontFamily: EvaTypography.scriptureFamily,
          fontSize: direction == TextDirection.rtl ? sizeArabic : size,
          fontWeight: FontWeight.w600,
          color: colors.ink,
        ),
        direction,
      ),
    );
  }
}

class JourneyRoleLine extends StatelessWidget {
  const JourneyRoleLine({super.key});

  static const double gapAbove = 4;

  static const double gapBelow = 14;

  static const double size = 10.5;

  static const double tracking = 1.68;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: gapAbove, bottom: gapBelow),
      child: Text(
        monoCapsText(context.l10n.journeyScribe, direction),
        textAlign: TextAlign.center,
        style: arabicAware(
          EvaTypography.monoCaps(colors).copyWith(
            fontSize: size,
            letterSpacing: direction == TextDirection.rtl ? 0 : tracking,

            color: colors.ink2,
          ),
          direction,
        ),
      ),
    );
  }
}
