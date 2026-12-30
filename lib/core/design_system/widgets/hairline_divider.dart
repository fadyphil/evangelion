import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class HairlineDivider extends StatelessWidget {
  const HairlineDivider({this.label, this.color, this.width, super.key});

  final String? label;

  final Color? color;

  final double? width;

  static const double thickness = 1;

  static const double labelGap = 10;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Color rule = color ?? colors.ink.withValues(alpha: 0.08);

    final Widget line = Container(height: thickness, color: rule);

    final String? text = label;
    if (text == null) {
      return SizedBox(width: width, height: thickness, child: line);
    }

    return SizedBox(
      height: EvaSpacing.lg,
      child: Row(
        children: <Widget>[
          Expanded(child: line),
          const SizedBox(width: labelGap),
          Text(
            text.toUpperCase(),
            style: arabicAware(
              EvaTypography.monoCaps(colors),
              Directionality.of(context),
            ).copyWith(color: colors.ink3, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: labelGap),
          Expanded(child: line),
        ],
      ),
    );
  }
}
