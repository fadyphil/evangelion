import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class StatTile extends StatelessWidget {
  const StatTile({required this.value, required this.label, super.key});

  final String value;

  final String label;

  static const double radius = 16;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 14,
  );

  static const double stackGap = EvaSpacing.xs;

  static const double valueSize = 11;

  static const double labelSize = 8.5;

  static const double labelTracking = 0.14;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final TextDirection direction = Directionality.of(context);
    return GlassSurface(
      radius: radius,
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            textAlign: TextAlign.center,

            style: arabicAware(
              EvaTypography.monoCaps(colors).copyWith(
                fontSize: valueSize,

                letterSpacing: 0,
                color: colors.ink,
                fontWeight: FontWeight.w400,
              ),
              direction,
            ),
          ),
          const SizedBox(height: stackGap),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,

            style: arabicAware(
              EvaTypography.monoCaps(colors).copyWith(
                fontSize: labelSize,
                letterSpacing: labelSize * labelTracking,

                color: colors.ink2,
                fontWeight: FontWeight.w400,
              ),
              direction,
            ),
          ),
        ],
      ),
    );
  }
}
