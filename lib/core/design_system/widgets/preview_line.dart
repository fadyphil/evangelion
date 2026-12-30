import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class PreviewLine extends StatelessWidget {
  const PreviewLine({required this.text, super.key});

  final String text;

  static const EdgeInsets margin = EdgeInsets.fromLTRB(2, 10, 2, 2);

  static const double baseSize = 16;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final double scaled = scaler.scale(PreviewLine.baseSize);

    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: PreviewLine.margin,

      child: AnimatedDefaultTextStyle(
        duration: animate ? EvaMotion.base : Duration.zero,
        curve: EvaMotion.baseCurve,
        style: arabicAware(
          EvaTypography.scriptureLatin(colors)
              .copyWith(fontSize: scaled, color: colors.ink2),
          Directionality.of(context),
        ),

        child: Text(text, textScaler: TextScaler.noScaling),
      ),
    );
  }
}
