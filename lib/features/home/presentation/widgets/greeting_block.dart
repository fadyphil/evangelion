import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class GreetingBlock extends StatelessWidget {
  const GreetingBlock({
    required this.period,
    required this.name,
    required this.chip,
    super.key,
  });

  final GreetingPeriod period;

  final String? name;

  final Widget chip;

  static const double nameSize = 23;

  static const double nameSizeArabic = 20;

  static const double captionGap = 2;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                monoCapsText(strings.greetingWord(period), direction),
                style: arabicAware(
                  EvaTypography.monoCaps(colors).copyWith(
                    letterSpacing: direction == TextDirection.rtl ? 0 : 0.16,
                    color: colors.ink2,
                  ),
                  direction,
                ),
              ),
              const SizedBox(height: captionGap),

              Text(
                strings.peaceWith(name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: arabicAware(
                  EvaTypography.textTheme(colors).headlineMedium!.copyWith(
                    fontFamily: EvaTypography.scriptureFamily,
                    fontSize: direction == TextDirection.rtl
                        ? nameSizeArabic
                        : nameSize,
                    fontWeight: FontWeight.w500,
                    color: colors.ink,
                  ),
                  direction,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: nameToChipGap),
        chip,
      ],
    );
  }

  static const double nameToChipGap = 12;
}
