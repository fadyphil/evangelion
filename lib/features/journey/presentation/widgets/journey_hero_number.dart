import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class JourneyHeroNumber extends StatelessWidget {
  const JourneyHeroNumber({required this.streak, super.key});

  final int streak;

  static const double size = 64;

  static const double lineHeight = 1;

  static const double shadowBlurDark = 40;

  static const double shadowBlurLight = 30;

  static const double shadowAlphaDark = 0.45;

  static const double shadowAlphaLight = 0.3;

  static const double gapAbove = 6;

  static const double gapBelow = 2;

  static const double subLineSize = 10.5;

  static const double subLineTracking = 1.68;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: gapAbove, bottom: gapBelow),
          child: Text(
            context.l10n.digits(streak),
            textAlign: TextAlign.center,
            maxLines: 1,
            style: arabicAware(
              EvaTypography.textTheme(colors).displayLarge!.copyWith(
                fontFamily: EvaTypography.scriptureFamily,
                fontSize: size,
                fontWeight: FontWeight.w600,
                color: colors.emberInk,
                height: lineHeight,
                shadows: <Shadow>[
                  Shadow(
                    color: colors.emberInk.withValues(
                      alpha: dark ? shadowAlphaDark : shadowAlphaLight,
                    ),
                    blurRadius: dark ? shadowBlurDark : shadowBlurLight,
                  ),
                ],
              ),
              direction,
            ),
          ),
        ),

        Text(
          monoCapsText(context.l10n.journeyStreakSub, direction),
          textAlign: TextAlign.center,
          style: arabicAware(
            EvaTypography.monoCaps(colors).copyWith(
              fontSize: subLineSize,
              letterSpacing: direction == TextDirection.rtl
                  ? 0
                  : subLineTracking,
              color: colors.ink2,
            ),
            direction,
          ),
        ),
      ],
    );
  }
}
